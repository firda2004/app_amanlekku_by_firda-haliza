import json
import math
import os
import numpy as np
import pandas as pd

from scipy.stats import spearmanr
from statsmodels.miscmodels.ordinal_model import OrderedModel

from sklearn.model_selection import train_test_split
from sklearn.metrics import (
    accuracy_score,
    precision_recall_fscore_support,
    mean_absolute_error,
    confusion_matrix,
    cohen_kappa_score,
)

# =========================
# Paths
# =========================
CSV_PATH = r"..\data\CLEANINGDATA.csv"
OUT_DIR = r".\outputs"

MODEL_JSON = os.path.join(OUT_DIR, "model_params.json")
BAB4_TXT = os.path.join(OUT_DIR, "bab4_summary.txt")
PROB_TABLE = os.path.join(OUT_DIR, "prob_table.csv")
SPEARMAN_CSV = os.path.join(OUT_DIR, "spearman_summary.csv")
METRICS_CSV = os.path.join(OUT_DIR, "metrics_detail.csv")

CM_DEP = os.path.join(OUT_DIR, "confusion_depresi.csv")
CM_ANX = os.path.join(OUT_DIR, "confusion_kecemasan.csv")
CM_STR = os.path.join(OUT_DIR, "confusion_stres.csv")

# =========================
# DASS mapping (1-based)
# =========================
STRESS = [1, 6, 8, 11, 12, 14, 18]
ANXIETY = [2, 4, 7, 9, 15, 19, 20]
DEPR = [3, 5, 10, 13, 16, 17, 21]

LABELS = ["Normal", "Ringan", "Sedang", "Berat", "Sangat Berat"]  # 1..5


def ensure_dir(path):
    os.makedirs(path, exist_ok=True)


def sum_scale(df, item_cols, idxs):
    cols = [item_cols[i - 1] for i in idxs]
    return df[cols].astype(float).sum(axis=1)


def categorize(scores, c1, c2, c3, c4):
    out = []
    for s in scores:
        if s <= c1:
            out.append(1)
        elif s <= c2:
            out.append(2)
        elif s <= c3:
            out.append(3)
        elif s <= c4:
            out.append(4)
        else:
            out.append(5)
    return np.array(out, dtype=int)


def sigmoid(z):
    return 1 / (1 + np.exp(-z))


def olr_prob(beta, theta4, x):
    pCum = [sigmoid(theta4[j] - beta * x) for j in range(4)]
    p = [0] * 5
    p[0] = pCum[0]
    p[1] = pCum[1] - pCum[0]
    p[2] = pCum[2] - pCum[1]
    p[3] = pCum[3] - pCum[2]
    p[4] = 1 - pCum[3]
    p = [max(0.0, float(v)) for v in p]
    s = sum(p)
    if s > 0:
        p = [v / s for v in p]
    return p


def majority_baseline(y_true):
    vals, cnts = np.unique(y_true, return_counts=True)
    maj = int(vals[np.argmax(cnts)])
    y_pred = np.full_like(y_true, maj)
    acc = float(accuracy_score(y_true, y_pred))
    return maj, acc


def metrics_pack(y_true, y_pred):
    acc = float(accuracy_score(y_true, y_pred))
    prec, rec, f1, _ = precision_recall_fscore_support(
        y_true, y_pred, average="macro", zero_division=0
    )
    mae = float(mean_absolute_error(y_true, y_pred))
    qwk = float(cohen_kappa_score(y_true, y_pred, weights="quadratic"))
    maj_class, maj_acc = majority_baseline(y_true)

    return {
        "accuracy": acc,
        "macro_precision": float(prec),
        "macro_recall": float(rec),
        "macro_f1": float(f1),
        "mae": mae,
        "qwk": qwk,
        "majority_class": int(maj_class),
        "majority_acc": float(maj_acc),
    }


def save_confusion_csv(path, y_true, y_pred):
    cm = confusion_matrix(y_true, y_pred, labels=[1, 2, 3, 4, 5])
    df_cm = pd.DataFrame(
        cm,
        index=[f"true_{i}" for i in range(1, 6)],
        columns=[f"pred_{i}" for i in range(1, 6)],
    )
    df_cm.to_csv(path, index=True)


def fit_one(X_np, y_np, name, cm_path):
    """
    X_np: numpy array shape (n, 1)
    y_np: numpy array shape (n,)
    """
    X_train, X_test, y_train, y_test = train_test_split(
        X_np, y_np, test_size=0.2, random_state=42, stratify=y_np
    )

    # ===== IMPORTANT FIX: feed numpy arrays only (no pandas index issues) =====
    model = OrderedModel(y_train.astype(int), X_train.astype(float), distr="logit")
    res = model.fit(method="bfgs", disp=False)

    probs = res.model.predict(res.params, exog=X_test.astype(float))  # (n,5)
    y_pred = probs.argmax(axis=1) + 1

    m = metrics_pack(y_test.astype(int), y_pred.astype(int))
    save_confusion_csv(cm_path, y_test.astype(int), y_pred.astype(int))

    # statsmodels stores params: [beta, thresholds...]
    beta = float(res.params[0])

    # thresholds extraction like your original script (robust)
    k_exog = res.model.k_vars
    th_params = res.params[k_exog:]
    thresholds = res.model.transform_threshold_params(th_params)[1:-1]
    theta = [float(t) for t in thresholds]  # len 4

    # OR + CI + p-value
    se_beta = float(res.bse[0])
    z = 1.96
    lo = beta - z * se_beta
    hi = beta + z * se_beta
    OR = math.exp(beta)
    OR_lo = math.exp(lo)
    OR_hi = math.exp(hi)
    pval = float(res.pvalues[0])

    return {
        "name": name,
        "beta": beta,
        "theta": theta,
        "se_beta": se_beta,
        "p_value": pval,
        "OR": OR,
        "OR_CI95": [OR_lo, OR_hi],
        "metrics": m,
    }


def main():
    ensure_dir(OUT_DIR)

    df = pd.read_csv(CSV_PATH)

    if df.shape[1] < 22:
        raise ValueError(
            f"Dataset minimal 22 kolom (1 X + 21 item DASS). Sekarang: {df.shape[1]} kolom."
        )

    x_col = df.columns[0]
    item_cols = list(df.columns[1:22])

    if df.shape[1] != 22:
        print(f"⚠️ Warning: expected 22 columns, got {df.shape[1]}.")
        print("   Aku pakai kolom pertama sebagai X dan 21 kolom berikutnya sebagai DASS items.")

    # Clean rows with NaN in required columns
    df = df.dropna(subset=[x_col] + item_cols).copy()

    # X and items numeric
    X = pd.to_numeric(df[x_col], errors="coerce")
    items = df[item_cols].apply(pd.to_numeric, errors="coerce")
    df = df.loc[X.notna() & items.notna().all(axis=1)].copy()

    X_np = df[[x_col]].astype(float).to_numpy()  # (n,1)

    # DASS scores (x2)
    dep_score = (sum_scale(df, item_cols, DEPR) * 2).astype(int)
    anx_score = (sum_scale(df, item_cols, ANXIETY) * 2).astype(int)
    str_score = (sum_scale(df, item_cols, STRESS) * 2).astype(int)

    # Categories 1..5
    y_dep = categorize(dep_score.to_numpy(), 9, 13, 20, 27)
    y_anx = categorize(anx_score.to_numpy(), 7, 9, 14, 19)
    y_str = categorize(str_score.to_numpy(), 14, 18, 25, 33)

    # Spearman
    rho_dep, p_dep = spearmanr(X_np[:, 0], dep_score.to_numpy())
    rho_anx, p_anx = spearmanr(X_np[:, 0], anx_score.to_numpy())
    rho_str, p_str = spearmanr(X_np[:, 0], str_score.to_numpy())

    spearman_df = pd.DataFrame(
        [
            {"domain": "Depresi", "rho": rho_dep, "p_value": p_dep, "n": len(df)},
            {"domain": "Kecemasan", "rho": rho_anx, "p_value": p_anx, "n": len(df)},
            {"domain": "Stres", "rho": rho_str, "p_value": p_str, "n": len(df)},
        ]
    )
    spearman_df.to_csv(SPEARMAN_CSV, index=False)

    # Fit + metrics
    dep_res = fit_one(X_np, y_dep, "Depresi", CM_DEP)
    anx_res = fit_one(X_np, y_anx, "Kecemasan", CM_ANX)
    str_res = fit_one(X_np, y_str, "Stres", CM_STR)

    # Prob table X=1..5
    rows = []
    for x in [1, 2, 3, 4, 5]:
        for domain, res in [("Depresi", dep_res), ("Kecemasan", anx_res), ("Stres", str_res)]:
            p = olr_prob(res["beta"], res["theta"], x)
            row = {"domain": domain, "x": x}
            for i, lab in enumerate(LABELS):
                row[f"P_{lab}"] = p[i]
            row["top_label"] = LABELS[int(np.argmax(p))]
            row["top_prob"] = float(np.max(p))
            row["expected_level"] = float(sum((i + 1) * p[i] for i in range(5)))
            rows.append(row)
    pd.DataFrame(rows).to_csv(PROB_TABLE, index=False)

    # Export model json for Flutter
    model_json = {
        "labels": LABELS,
        "models": {
            "depression": {"beta": dep_res["beta"], "theta": dep_res["theta"]},
            "anxiety": {"beta": anx_res["beta"], "theta": anx_res["theta"]},
            "stress": {"beta": str_res["beta"], "theta": str_res["theta"]},
        },
    }
    with open(MODEL_JSON, "w", encoding="utf-8") as f:
        json.dump(model_json, f, ensure_ascii=False, indent=2)

    # Metrics CSV
    metrics_rows = []
    for r in [dep_res, anx_res, str_res]:
        m = r["metrics"].copy()
        m["domain"] = r["name"]
        metrics_rows.append(m)

    metrics_df = pd.DataFrame(metrics_rows)[
        [
            "domain",
            "accuracy",
            "macro_precision",
            "macro_recall",
            "macro_f1",
            "mae",
            "qwk",
            "majority_class",
            "majority_acc",
        ]
    ]
    metrics_df.to_csv(METRICS_CSV, index=False)

    # Bab 4 summary text
    def pct(x): return f"{x*100:.1f}%"

    lines = []
    lines.append("BAB 4 — EVALUASI MODEL (OLR)")
    lines.append("=" * 60)
    lines.append(f"Jumlah responden: {len(df)}")
    lines.append("")
    lines.append("A. Korelasi Spearman X (Tekanan Ekonomi) vs Skor DASS-21 (x2)")
    lines.append(f"- Depresi:   rho={rho_dep:.3f}, p={p_dep:.2e}")
    lines.append(f"- Kecemasan: rho={rho_anx:.3f}, p={p_anx:.2e}")
    lines.append(f"- Stres:     rho={rho_str:.3f}, p={p_str:.2e}")
    lines.append("")
    lines.append("B. Metrik Evaluasi (split 80/20, stratified)")
    lines.append("Catatan awam:")
    lines.append("- Accuracy: berapa % prediksi tepat persis.")
    lines.append("- Macro Precision/Recall/F1: adil untuk semua kelas (Normal..Sangat Berat).")
    lines.append("- MAE: rata-rata meleset berapa tingkat (ordinal).")
    lines.append("- QWK: kesepakatan ordinal (lebih tinggi = lebih baik).")
    lines.append("- Baseline majority: akurasi kalau cuma nebak kelas terbanyak.")
    lines.append("")

    header = (
        f"{'Domain':10} | {'Acc':>7} | {'P_macro':>7} | {'R_macro':>7} | {'F1':>7} | "
        f"{'MAE':>5} | {'QWK':>5} | {'BaseAcc':>7}"
    )
    lines.append(header)
    lines.append("-" * len(header))

    for r in [dep_res, anx_res, str_res]:
        m = r["metrics"]
        lines.append(
            f"{r['name']:<10} | {pct(m['accuracy']):>7} | {pct(m['macro_precision']):>7} | "
            f"{pct(m['macro_recall']):>7} | {pct(m['macro_f1']):>7} | "
            f"{m['mae']:5.2f} | {m['qwk']:5.2f} | {pct(m['majority_acc']):>7}"
        )

    lines.append("")
    lines.append("C. Parameter OLR (untuk interpretasi)")
    for r in [dep_res, anx_res, str_res]:
        lines.append(
            f"- {r['name']}: beta={r['beta']:.3f}, OR={r['OR']:.2f} "
            f"(CI95% {r['OR_CI95'][0]:.2f}–{r['OR_CI95'][1]:.2f}), p={r['p_value']:.2e}"
        )

    lines.append("")
    lines.append("Catatan penting:")
    lines.append("- Model OLR hanya memakai X (Tekanan Ekonomi) → estimasi risiko populasi, bukan diagnosis individu.")
    lines.append("- Untuk data ordinal, MAE & QWK membantu menilai apakah model meleset dekat atau jauh.")
    lines.append("- Bandingkan accuracy dengan BaseAcc agar terlihat model lebih baik dari tebak kelas terbanyak.")
    lines.append("")

    with open(BAB4_TXT, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))

    print("✅ Done. Outputs:")
    print("-", MODEL_JSON)
    print("-", BAB4_TXT)
    print("-", PROB_TABLE)
    print("-", SPEARMAN_CSV)
    print("-", METRICS_CSV)
    print("-", CM_DEP)
    print("-", CM_ANX)
    print("-", CM_STR)


if __name__ == "__main__":
    main()