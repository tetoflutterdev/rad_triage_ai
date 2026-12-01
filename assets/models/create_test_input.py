import numpy as np

rng = np.random.default_rng(42)
data = rng.normal(0, 1, size=(1, 3, 224, 224)).astype(np.float32)

np.save(r".\ml_models\exports\chexpert_test_input.npy", data)

print("Saved successfully")
print("Shape:", data.shape)
print("Dtype:", data.dtype)
