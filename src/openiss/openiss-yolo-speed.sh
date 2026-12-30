#!/encs/bin/tcsh

#SBATCH --job-name openiss-yolo         ## Job name
#SBATCH --mail-type=ALL                 ## Receive all email type notifications
#SBATCH --chdir=./                      ## Use currect directory as working directory (default) 
#SBATCH -o openiss-yolo-output-%A.log   ## Specify output file name

## Request Resources (GPU is default; comment --gpus=1 and uncomment
## --cpus-per-task=32 below to run on CPUs only)
#SBATCH --mem=20G
#SBATCH --ntasks=1
##SBATCH --cpus-per-task=32             ## Uncomment for CPU-only jobs
#SBATCH --cpus-per-task=8
#SBATCH --gpus=1
#SBATCH --exclude=speed-19             ## Avoid the AMD GPU node; TF[and-cuda] needs NVIDIA

# Load required modules
module load anaconda3/2023.03/default

# Define environment variables
set ENV_NAME = yolo-env
set ENV_DIR = /speed-scratch/$USER/envs
set ENV_PATH = $ENV_DIR/$ENV_NAME

mkdir -p $ENV_DIR/tmp
mkdir -p $ENV_DIR/pkgs
mkdir -p $ENV_DIR/cache
mkdir -p $ENV_DIR/keras

setenv TMP $ENV_DIR/tmp
setenv TMPDIR $ENV_DIR/tmp
setenv CONDA_PKGS_DIRS $ENV_DIR/pkgs
setenv PIP_CACHE_DIR $ENV_DIR/cache
setenv KERAS_HOME $ENV_DIR/keras

# Check if the environment already exists
if ( -d "$ENV_PATH" ) then
    echo "Environment $ENV_NAME already exists at $ENV_PATH. Activating it..."
    echo "======================================================================"
    conda activate "$ENV_PATH"
    if ($status != 0) then
        echo "Error: Failed to activate Conda environment."
        exit 1
    endif
else
    echo "Creating Conda environment $ENV_NAME at $ENV_PATH..."
    echo "======================================================================"
    conda env create -f environment.yml -p $ENV_PATH >& conda-create.log
    if ($status != 0) then
        cat conda-create.log
        echo "Error: Failed to create Conda environment."
        exit 1
    endif

    echo "Activating Conda environment $ENV_NAME..."
    echo "======================================================================"
    conda activate "$ENV_PATH"
    
    if ($status != 0) then
        echo "Error: Failed to activate Conda environment."
        exit 1
    endif
endif

# Download YOLOv3 weights
if (! -e yolov3.weights || -z yolov3.weights) then
    echo "Downloading YOLOv3 weights..."
    echo "============================="
    wget https://pjreddie.com/media/files/yolov3.weights
else
    echo "YOLOv3 weights already exist. Skipping download..."
    echo "=================================================="
endif

# Convert the Darknet YOLO model to a Keras model
if (! -e model_data/yolo.h5 || -z model_data/yolo.h5) then
    echo "Keras model NOT found. Converting Darknet YOLO model to Keras format..."
    echo "======================================================================="
    srun -n 1 python convert.py yolov3.cfg yolov3.weights model_data/yolo.h5
else
    echo "Keras model already exists. Skipping conversion..."
    echo "=================================================="
endif

date
echo "======================================================================"
# Run YOLO video processing - image example
#echo "Running non-interactive YOLO image processing..."
#echo "================================================"
#srun -n 1 python yolo_video.py --model model_data/yolo.h5 --classes model_data/coco_classes.txt --image

# Run YOLO video processing - video example (non-interactive)
echo "Running non-interactive YOLO video processing..."
echo "================================================"
srun -n 1 python yolo_video.py --input video/v1.avi --output video/001.avi

echo "======================================================================"
date

# Deactivate Conda env
echo "Deactivating Conda environment..."
conda deactivate
echo "================================ DONE ================================" 
