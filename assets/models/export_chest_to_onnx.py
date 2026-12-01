import json
from pathlib import Path

import numpy as np
import torch
import torchvision
import onnx
import onnxruntime as ort

from safetensors.torch import load_file


BASE = Path(__file__).resolve().parent
MODEL_DIR = BASE / "ml_models" / "source" / "chest_chexpert"
WEIGHTS_PATH = MODEL_DIR / "pytorch_model.safetensors"
CONFIG_PATH = MODEL_DIR / "config.json"
OUTPUT_DIR = BASE / "ml_models" / "exports"
ONNX_PATH = OUTPUT_DIR / "chest_chexpert.onnx"


class ChestCheXpertModel(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.densenet = torchvision.models.densenet121(weights=None)
        self.densenet.classifier = torch.nn.Linear(1024, 14)

    def forward(self, x):
        return self.densenet(x)


def main():
    print("PyTorch:", torch.__version__)
    print("Torchvision:", torchvision.__version__)
    print("ONNX Runtime:", ort.__version__)

    if not WEIGHTS_PATH.exists():
        raise FileNotFoundError(f"Checkpoint not found: {WEIGHTS_PATH}")

    with open(CONFIG_PATH, "r", encoding="utf-8") as f:
        config = json.load(f)

    labels = config["labels"]
    if len(labels) != 14:
        raise ValueError(f"Expected 14 labels, found {len(labels)}")

    print("\nLoading checkpoint...")
    state_dict = load_file(str(WEIGHTS_PATH), device="cpu")
    print("Checkpoint tensors:", len(state_dict))

    model = ChestCheXpertModel()

    # Check exact key compatibility before loading.
    model_keys = set(model.state_dict().keys())
    checkpoint_keys = set(state_dict.keys())

    missing = sorted(model_keys - checkpoint_keys)
    unexpected = sorted(checkpoint_keys - model_keys)

    if missing or unexpected:
        print("\nCHECKPOINT KEY MISMATCH")
        print("Missing keys:", missing[:20])
        print("Unexpected keys:", unexpected[:20])
        raise RuntimeError("Checkpoint does not exactly match the model architecture.")

    print("All checkpoint keys match.")

    # No silently ignored weights.
    model.load_state_dict(state_dict, strict=True)
    model.eval()
    print("All weights loaded successfully with strict=True.")

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    # Fixed input shape for the initial Android model.
    dummy_input = torch.randn(1, 3, 224, 224, dtype=torch.float32)

    print("\nExporting ONNX...")
    with torch.no_grad():
        torch.onnx.export(
            model,
            dummy_input,
            str(ONNX_PATH),
            export_params=True,
            opset_version=17,
            do_constant_folding=True,
            input_names=["image"],
            output_names=["logits"],
        )

    print("ONNX exported:", ONNX_PATH)

    print("\nChecking ONNX structure...")
    onnx_model = onnx.load(str(ONNX_PATH))
    onnx.checker.check_model(onnx_model)
    print("ONNX checker: PASSED")

    print("\nComparing PyTorch and ONNX Runtime outputs...")
    session = ort.InferenceSession(
        str(ONNX_PATH),
        providers=["CPUExecutionProvider"],
    )

    test_input = np.random.default_rng(42).standard_normal(
        (1, 3, 224, 224)
    ).astype(np.float32)

    with torch.no_grad():
        pytorch_output = model(
            torch.from_numpy(test_input)
        ).cpu().numpy()

    onnx_output = session.run(
        ["logits"],
        {"image": test_input},
    )[0]

    max_abs_diff = float(np.max(np.abs(pytorch_output - onnx_output)))
    mean_abs_diff = float(np.mean(np.abs(pytorch_output - onnx_output)))

    print("PyTorch output shape:", pytorch_output.shape)
    print("ONNX output shape:", onnx_output.shape)
    print("Maximum absolute difference:", max_abs_diff)
    print("Mean absolute difference:", mean_abs_diff)

    if not np.allclose(
        pytorch_output,
        onnx_output,
        rtol=1e-3,
        atol=1e-4,
    ):
        raise RuntimeError(
            "Parity test FAILED. Do not use this ONNX model yet."
        )

    print("\nPARITY TEST: PASSED")
    print("Output labels:")
    for index, label in enumerate(labels):
        print(f"{index}: {label}")

    print("\nSUCCESS: ONNX model is ready for the next validation stage.")


if __name__ == "__main__":
    main()
