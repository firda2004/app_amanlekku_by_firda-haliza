import 'dart:math';

double _sigmoid(double z) => 1.0 / (1.0 + exp(-z));

class OLRModel {
  final double beta;
  final List<double> theta; // 4 thresholds

  OLRModel({required this.beta, required this.theta}) : assert(theta.length == 4);

  List<double> predictProbs(double x) {
    final pCum = List<double>.filled(4, 0.0);
    for (int j = 0; j < 4; j++) {
      final eta = theta[j] - beta * x; // P(Y<=j)=sigmoid(theta_j - beta*x)
      pCum[j] = _sigmoid(eta);
    }

    final p = List<double>.filled(5, 0.0);
    p[0] = pCum[0];
    p[1] = pCum[1] - pCum[0];
    p[2] = pCum[2] - pCum[1];
    p[3] = pCum[3] - pCum[2];
    p[4] = 1.0 - pCum[3];

    // normalize small float drift
    for (int i = 0; i < 5; i++) {
      if (p[i] < 0) p[i] = 0;
    }
    final s = p.reduce((a, b) => a + b);
    if (s > 0) {
      for (int i = 0; i < 5; i++) {
        p[i] /= s;
      }
    }
    return p;
  }

  int predictClass(double x) {
    final p = predictProbs(x);
    int best = 0;
    for (int i = 1; i < p.length; i++) {
      if (p[i] > p[best]) best = i;
    }
    return best + 1; // 1..5
  }

  double expectedLevel(double x) {
    final p = predictProbs(x);
    double s = 0;
    for (int i = 0; i < p.length; i++) {
      s += (i + 1) * p[i];
    }
    return s; // 1..5
  }
}