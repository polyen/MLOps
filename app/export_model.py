import torch
import torchvision.models as models
import ssl

# Fix SSL certificate verification issue for downloading weights
ssl._create_default_https_context = ssl._create_unverified_context

try:
    model = models.resnet50(weights=models.ResNet50_Weights.IMAGENET1K_V2)
    print("Loaded model with pre-trained ImageNet weights")
except Exception as e:
    print(f"Could not load pre-trained weights: {e}")
    print("Loading model without pre-trained weights...")
    model = models.resnet50(weights=None)
    print("Loaded model without pre-trained weights")

model.eval()

dummy_input = torch.randn(1, 3, 224, 224)
output_path = "model.pt"

traced_model = torch.jit.trace(model, dummy_input)
traced_model.save(output_path)