import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'olr.dart';

class ModelPack {
  final List<String> labels;
  final OLRModel depression;
  final OLRModel anxiety;
  final OLRModel stress;

  ModelPack({
    required this.labels,
    required this.depression,
    required this.anxiety,
    required this.stress,
  });

  static Future<ModelPack> load() async {
    final raw = await rootBundle.loadString('assets/model_params.json');
    final j = jsonDecode(raw);

    OLRModel parse(String key) {
      final m = j["models"][key];
      return OLRModel(
        beta: (m["beta"] as num).toDouble(),
        theta: (m["theta"] as List).map((e) => (e as num).toDouble()).toList(),
      );
    }

    return ModelPack(
      labels: (j["labels"] as List).cast<String>(),
      depression: parse("depression"),
      anxiety: parse("anxiety"),
      stress: parse("stress"),
    );
  }
}