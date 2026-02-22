import torch
from torchvision import transforms
from PIL import Image

model = torch.jit.load("model.pt")
model.eval()

preprocess = transforms.Compose([
    transforms.Resize((224, 224)),
    transforms.ToTensor(),
])

def predict(image_path):
    image = Image.open(image_path).convert('RGB')
    input_tensor = preprocess(image).unsqueeze(0)

    with torch.no_grad():
        output = model(input_tensor)
        class_idx = output.argmax(dim=1).item()
        print(f"Predicted class index: {class_idx}")

if __name__ == "__main__":
    image_path = "test_image.png"
    predict(image_path)

