import inspect
import onnx2tf.onnx2tf as mod

source = inspect.getsource(mod.convert).splitlines()

for i, line in enumerate(source):
    if any(key in line for key in [
        "download_test_image_data",
        "custom_input_op_name_np_data_path",
        "test_data_nhwc",
    ]):
        start = max(0, i - 8)
        end = min(len(source), i + 12)
        print("\n" + "=" * 65)
        print(f"Found at line {i+1}")
        for j in range(start, end):
            print(f"{j+1}: {source[j]}")
