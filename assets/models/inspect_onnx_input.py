import onnx

model = onnx.load(r".\ml_models\exports\chest_chexpert.onnx")

initializer_names = {x.name for x in model.graph.initializer}

for inp in model.graph.input:
    if inp.name not in initializer_names:
        dims = [
            d.dim_value if d.HasField("dim_value") else d.dim_param
            for d in inp.type.tensor_type.shape.dim
        ]
        print("Input name:", inp.name)
        print("Input shape:", dims)
        print("Input type:", inp.type.tensor_type.elem_type)
