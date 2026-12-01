import sys
import numpy as np
import onnx2tf.onnx2tf as converter

input_file = r".\ml_models\exports\chest_chexpert.onnx"
test_file = r".\ml_models\exports\chexpert_test_input.npy"
output_dir = r".\ml_models\exports\chest_chexpert_tflite"

# Load local NCHW test input and convert it to NHWC
test_data = np.load(test_file).transpose(0, 2, 3, 1).copy()

# Replace the automatic test-image download
converter.download_test_image_data = lambda: test_data

# Run the normal converter
sys.argv = [
    "onnx2tf",
    "-i", input_file,
    "-o", output_dir,
    "-cind", "image", test_file,
    "-cotof",
    "-v", "info",
]

converter.main()
