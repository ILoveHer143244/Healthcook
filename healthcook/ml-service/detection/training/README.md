# Training the ingredient detector

1. Decide your classes (start with the ~40-50 ingredients your recipes use most).
   Write them to `classes.txt`, one per line. The ORDER MUST NOT CHANGE after you start labeling.
   (See `classes.example.txt`.)
2. Photograph ingredients (put photos in `dataset/raw_images/<category>/<ingredient>/`).
3. Label in CVAT with the SAME names as classes.txt. Export as Ultralytics YOLO Detection (or YOLO 1.1).
4. Split 70/20/10 into `dataset/yolo/images|labels/{train,val,test}`. Split by photo session, not randomly per image.
5. Edit `data.yaml` (paths + class names in the same order as classes.txt).
6. Train on Google Colab:
       from ultralytics import YOLO
       model = YOLO("yolov8s.pt")
       model.train(data="data.yaml", epochs=100, imgsz=640)
7. Evaluate on the TEST split only:
       model.val(data="data.yaml", split="test")
   Record precision, recall, mAP@0.5, mAP@0.5:0.95 and the confusion matrix for Chapter 2/3.
8. Copy `runs/detect/train/weights/best.pt` to `ml-service/detection/models/best.pt`.
