# OpenISS Examples on SPEED HPC

This folder contains example scripts to run **OpenISS** case studies on the SPEED HPC cluster at Concordia University.

Both companion repositories have been updated to TensorFlow 2.15 / Keras 2.15 (`tf.keras`-compatible)
so they run on current SPEED GPU nodes (NVIDIA A100 MIG, V100, etc.) and CPU nodes without loading a
CUDA module. TensorFlow is installed with its bundled CUDA libraries via `tensorflow[and-cuda]` in each
repo's `environment.yml`.

<!-- TOC --><a id="openiss-reid-tfk"></a>
## OpenISS Person Re-Identification
Case study on re-identifying persons using deep learning.

**Project repo**: [openiss-reid-tfk](https://github.com/NAG-DevOps/openiss-reid-tfk)

<!-- TOC --><a id="prerequisites-openiss-reid"></a>
### Prerequisites

- **Dataset:** `Market1501`
   - Train images: 12,936
   - Query images: 3,368
   - Gallery images: 15,913

- **Environment Setup:**

    The [openiss-reid-tfk](https://github.com/NAG-DevOps/openiss-reid-tfk) repo includes `environment.yml`
    (Python 3.10, TensorFlow 2.15 with CUDA support, Keras 2.15, SciPy, h5py).
    The provided job script creates the environment in `/speed-scratch/$USER/envs/reid-env` if it does
    not exist yet. Refer to the Speed manual
    [Creating Virtual Environments](https://nag-devops.github.io/speed-hpc/#anaconda) for details.

<!-- TOC --><a id="configuration-and-execution-openiss-reid"></a>
### Configuration and Execution

- Log into Speed and navigate to your speed-scratch directory:
```shell
ssh $USER@speed.encs.concordia.ca
cd /speed-scratch/$USER/
```

- Clone [openiss-reid-tfk](https://github.com/NAG-DevOps/openiss-reid-tfk) GitHub repo

- Navigate to the `datasets/` directory to download the dataset, make the script `get_dataset_market1501.sh` executable, and run it:
```
chmod u+x *.sh && ./get_dataset_market1501.sh
```

- Download `openiss-reid-speed.sh` from [this repository](https://github.com/NAG-DevOps/speed-hpc/tree/master/src/openiss) and place it in the repo directory

- Adjust the files as needed
  - In `reid.py` set the number of epochs (`g_epochs=120` by default)
  - In `openiss-reid-speed.sh` comment/uncomment the resource allocation lines for either CPU or GPU, depending on the target node (GPU is default). Ensure that only one type (CPU or GPU) is requested.

  The ImageNet ResNet-50 weights are downloaded automatically on first run. The job script sets
  `KERAS_HOME=/speed-scratch/$USER/envs/keras` so the cached weights go to scratch rather than your
  home directory (which has a small quota).

- Submit the job:

    For GPU nodes: `sbatch -p pg openiss-reid-speed.sh` (or `sbatch openiss-reid-speed.sh` on the
    default `ps` partition with A100 MIG GPUs)

    For CPU nodes: `sbatch openiss-reid-speed.sh` after switching the resource lines to CPU-only

<!-- TOC --><a id="performance-openiss-reid"></a>
### Performance

Training for 120 epochs, the historical results for different Speed configurations were:

|      Resource     |      Time      |
| ----------------- | -------------- |
|       1 GPU       |  ~5h 25 mins   |
|      32 CPUs      |  ~55h 7 mins   |

These figures were measured with the older TensorFlow 1.x software stack on previous-generation
hardware. With TensorFlow 2.15 on a current A100 MIG 2g.20gb GPU, one training epoch
(185 steps) took roughly 3--15 minutes depending on node load, so a full 120-epoch run
takes on the order of 6--30 hours.

<!-- TOC --><a id="openiss-yolov3"></a>
## OpenISS keras-yolo3

This is a case study example on object detection in images and videos.

**Project repo**: [openiss-yolov3](https://github.com/NAG-DevOps/openiss-yolov3)

<!-- TOC --><a id="prerequisites-openiss-yolov3"></a>
### Prerequisites

- **Images and Videos:**

    Images and videos can be from any source, but a sample video and images are provided in `video` and `image` folders [here](https://github.com/NAG-DevOps/openiss-yolov3).

- **YOLOv3 weights:**

    The YOLOv3 weights can be downloaded from [YOLO website](http://pjreddie.com/darknet/yolo/). However the scripts provided include a command to `wget` the weights automatically.

- **Environment Setup:**

    The [openiss-yolov3](https://github.com/NAG-DevOps/openiss-yolov3) repo now includes `environment.yml`
    (Python 3.10, TensorFlow 2.15 with CUDA support, Keras 2.15, OpenCV with GUI support, Pillow, h5py, SciPy).
    The scripts create the environment in `/speed-scratch/$USER/envs/yolo-env` if it does not exist yet,
    and refer to the Speed manual [Creating Virtual Environments](https://nag-devops.github.io/speed-hpc/#anaconda)
    for detailed information.

<!-- TOC --><a id="configuration-and-execution-openiss-yolov3"></a>
### Configuration and Execution

- Log into Speed and navigate to your speed-scratch directory:
```shell
ssh $USER@speed.encs.concordia.ca
cd /speed-scratch/$USER/
```

**Note**: To see a live video in an interactive session, enable X11 forwarding. Linux can run X11, however, use MobaXterm or Putty on Windows and XQuartz on MacOS.

- Clone [openiss-yolov3](https://github.com/NAG-DevOps/openiss-yolov3) GitHub repo

<!-- TOC --><a id="run-non-interactive-openiss-yolov3"></a>
#### Run Non-interactive Script

- Download `openiss-yolo-speed.sh` from [this repository](https://github.com/NAG-DevOps/speed-hpc/tree/master/src/openiss), place it in the repo directory, and submit:

```shell
sbatch openiss-yolo-speed.sh
```

The script performs the following:
- Configures job resources and paths for Conda environments (GPU is requested by default; comment out `--gpus=1` and uncomment `--cpus-per-task=32` for a CPU-only job).
- Creates, or activates the Conda environment, and installs required packages if necessary.
- Downloads YOLOv3 weights.
- Converts the Darknet YOLO model to Keras format.
- Runs YOLO inference on a sample video.
- Deactivates the Conda environment.

<!-- TOC --><a id="run-interactive-openiss-yolov3"></a>
#### Run Interactive Script

**Note:** To run an interactive job, use `ssh -X` or `ssh -Y`.

- Request resources with `salloc` command
```shell
salloc -p pg --mem=20G -n 1 --cpus-per-task=8 --gpus=1 --x11=first
```

- Download `openiss-yolo-interactive.sh` from [this repository](https://github.com/NAG-DevOps/speed-hpc/tree/master/src/openiss), then run it from the repo directory:
```shell
tcsh ./openiss-yolo-interactive.sh
```

- A pop up window will show a classified live video.

For Tiny YOLOv3, it can be run in the same way, but you will need to specify model path and anchor path with `--model model_file` and `--anchors anchor_file`.

<!-- TOC --><a id="performance-openiss-yolov3"></a>
### Performance

Time in minutes for processing the sample video with different hardware configurations (V100 and Tesla P6). These are historical figures measured with the older TensorFlow 1.x stack using `multi_gpu_model()`. The updated code uses `tf.distribute.MirroredStrategy` for multi-GPU training/inference.

**Note**: For YOLO inference (video/images), the scripts default to `--gpus=1` and run fast on a single GPU (~0.043 s/frame on A100). For training, use `tf.distribute.MirroredStrategy` as described in the companion repo READMEs.

|   1GPU-P6     |    1GPU-V100  |    2GPU-V100  |    32CPU       |
| --------------|-------------- |-------------- |----------------|
|    22.45      |   17.15       |   23.33       |     60.42      |
|    22.15      |   17.54       |   23.08       |     60.18      |
|    22.18      |   17.18       |   23.13       |     60.47      |

With TensorFlow 2.15 on a current A100 MIG 2g.20gb GPU, inference takes about 0.05 s/frame
(~30x faster than on a single CPU core), or roughly 10 minutes for the 11,781-frame sample video.
