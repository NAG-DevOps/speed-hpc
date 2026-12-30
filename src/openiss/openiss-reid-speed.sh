#!/encs/bin/tcsh

#SBATCH --job-name openiss-reid         ## Job name
#SBATCH --mail-type=ALL                 ## Receive all email type notifications
#SBATCH --chdir=./                      ## Use currect directory as working directory
#SBATCH -o openiss-reid-output-%A.log   ## Specify output file

## Request Resources (GPU is default; comment --gpus=1 and uncomment
## --cpus-per-task=32 below to run on CPUs only)
#SBATCH --mem=20G
##SBATCH --cpus-per-task=32             ## Uncomment for CPU-only jobs
#SBATCH --cpus-per-task=8
#SBATCH --gpus=1

# Load required modules
module load anaconda3/2023.03/default

# Define environment variables
set ENV_NAME = reid-env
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

date
echo "======================================================================"

echo "Running reid.py..."
srun python reid.py

echo "======================================================================"
date

# Deactivate Conda env
echo "Deactivating Conda environment..."
conda deactivate

echo "================================ DONE ================================"
