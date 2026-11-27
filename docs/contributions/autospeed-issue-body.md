### Summary

The AutoSpeed ONNX model already outputs class **probabilities** (the detection head applies `sigmoid` in eval mode),
but the VisionPilot C++ post-processing applies `sigmoid` again before comparing with `conf_thres = 0.6`. Because
sigmoid is monotonic, `sigmoid(p) >= 0.6` is equivalent to `p >= ln(0.6/0.4) ≈ 0.405`. So the configured threshold of
0.6 behaves like a probability threshold of ~0.405, and all reported scores are compressed into [0.5, 0.731].

The same double sigmoid exists in the Python inference code of `auto_speed`, so the C++ port faithfully reproduces it.
The training/validation code, however, treats the outputs as probabilities without an extra sigmoid.

I am not proposing to change the detection behaviour (see measurements below, the lower effective threshold seems to
help with distant CIPOs). I am proposing to make the threshold mean what it says.

### Evidence

Versions: `autoware.privately-owned-vehicles` @ `768d3d8d` (`main` as of 2026-11-27; first found on `65375ec2cf`),
`auto_speed` @ `b62e55b93b`.

1. **The model outputs probabilities.**
   - `auto_speed/Models/model_components/auto_speed/auto_speed_head.py:66`:
     `return torch.cat(tensors=(box * self.strides, cls.sigmoid()), dim=1)` (eval mode).
   - The shipped `VisionPilot/modules/models/weights/autospeed_fp32.onnx` ends with
     `Concat(Mul(box), Sigmoid(cls))`; class channels 4–7 are in [0, 1].
2. **Training/validation uses them as probabilities.** `auto_speed/Models/training/auto_speed_util.py:124`
   (`non_max_suppression`, `confidence_threshold=0.001`) thresholds `outputs[:, 4:]` directly; called from
   `auto_speed_trainer.py:495`. The INT8 QDQ evaluation (`exports/quantization/auto_speed_qdq.py:227`) does the same.
3. **Inference applies sigmoid again.**
   - VisionPilot C++: `VisionPilot/modules/models/src/auto_speed.cpp:138`
     `const float prob = 1.f / (1.f + std::exp(-data[(4 + c) * N + n]));`, compared at `:146` with `conf_thres`
     (default 0.6, `include/models/auto_speed.hpp:57`; the comment at `:54` calls it a "sigmoid class probability threshold").
   - `auto_speed/Models/inference/auto_speed_infer.py:69`: `torch.max(class_probs.sigmoid(), dim=1)`, `conf_thres=0.6`.
   - `auto_speed/Models/visualizations/video_visualization.py:69`: `1 / (1 + np.exp(-class_probs))`, `conf_thres=0.6`.
4. Downstream, the score is only used for the threshold and NMS ordering (`longitudinal_fusion.cpp` uses class and box),
   so NMS results are identical between "double sigmoid + 0.6" and "single sigmoid + 0.405".

### Measured impact

I re-implemented the VisionPilot pre/post-processing in Python (onnxruntime, CPU) and ran AutoSpeed on two public dashcam
clips (Udacity `CarND-Advanced-Lane-Lines`, MIT licence, 1280×720, camera HFOV ≈ 58°, calibrated with my own ground
homography). "Current" = double sigmoid at 0.6 (= p ≥ 0.405); "probability 0.6" = no extra sigmoid at 0.6.

| Clip | Frames | Boxes, current / prob. 0.6 | Frames with a CIPO (class 1/2), current / prob. 0.6 |
|---|---|---|---|
| project_video (highway) | 1260 | 3506 / 2735 | 10 / 0 |
| challenge_video (highway) | 484 | 3378 / 2530 | 109 / 25 |

Inspecting the CIPOs that only pass at the current (lower) effective threshold: they are small (13–19 px wide) but real
vehicles in the ego lane, about 40–70 m ahead (crops attached). So simply removing the extra sigmoid while keeping 0.6
would reduce CIPO recall on these clips. I did not have labels, so I could not measure precision/recall properly.

![CIPO crops: detections that pass only at the current effective threshold](https://raw.githubusercontent.com/zelihaguven/av-study/main/04-perception/results/autospeed_diff/cipo_crops.png)

![Full frame: green = passes both thresholds, red = only the current (double-sigmoid) threshold](https://raw.githubusercontent.com/zelihaguven/av-study/main/04-perception/results/autospeed_diff/challenge_video_0050.png)

Scripts: [autospeed_threshold.py](https://github.com/zelihaguven/av-study/blob/main/04-perception/src/autospeed_threshold.py), Python port of the pre/post-processing: [inspect_model.py](https://github.com/zelihaguven/av-study/blob/main/04-perception/src/inspect_model.py).

### Suggested fix

Option A (keeps current behaviour, fixes semantics; my suggestion):
- Remove the extra sigmoid in `auto_speed.cpp:138` (use the probability directly).
- Set the default `conf_thres` to `0.4` (≈ the current effective value 0.405) and update the comment.
- Apply the same change to `auto_speed_infer.py:69` and `video_visualization.py:69` in `auto_speed`.

Option B (if 0.6 on probabilities was the original intent):
- Remove the extra sigmoid and keep 0.6, accepting fewer detections, ideally after validating on labelled data that
  the drop is mostly false positives.

Either way, the reported scores become real probabilities, which matters for anyone tuning thresholds or using the
score downstream (e.g. weighting the AutoSpeed measurement in the longitudinal fusion).

Happy to open a PR for Option A if that direction sounds right. Which threshold was intended?

---
_Generated by [Claude Code](https://claude.ai/code)_
