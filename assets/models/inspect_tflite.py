import tensorflow as tf
import os

folder = r".\ml_models\exports\chest_chexpert_tflite"

for filename in os.listdir(folder):
    if filename.endswith(".tflite"):
        path = os.path.join(folder, filename)
        interpreter = tf.lite.Interpreter(model_path=path)
        interpreter.allocate_tensors()

        print("\nMODEL:", filename)
        print("SIZE:", os.path.getsize(path) / (1024 * 1024), "MB")
        print("INPUT:", interpreter.get_input_details())
        print("OUTPUT:", interpreter.get_output_details())
