#!/encs/bin/tcsh
#SBATCH --job-name=OpenFOAM14-single
#SBATCH --nodes=1
#SBATCH --ntasks=4
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-task=1
#SBATCH --hint=nomultithread
#SBATCH --mem=10Gb
#SBATCH --output=openfoam14-single-%j.out

set CASE_DIR = /speed-scratch/$USER/OpenFOAM-test/single-node/cavity
cd /speed-scratch/$USER/OpenFOAM-test/single-node/cavity

module purge
module load GCC/15.2.0
module load OpenMPI/5.0.10
module load OpenFOAM/14-20261008

set nonomatch
source $FOAM_CSH
unset nonomatch

cd "$CASE_DIR"
if ( $status != 0 ) exit 1

if ( ! -f "$CASE_DIR/system/controlDict" ) then
    echo "ERROR: controlDict not found"
    exit 1
endif

if ( ! -f "$CASE_DIR/system/decomposeParDict" ) then
    echo "ERROR: decomposeParDict not found"
    exit 1
endif

setenv CORES $SLURM_NTASKS
setenv OMP_NUM_THREADS 1

echo "========================================"
echo "OpenFOAM version:"
foamVersion

echo "OpenMPI version:"
mpirun --version

echo "Allocated nodes:"
scontrol show hostnames "$SLURM_JOB_NODELIST"

echo "MPI processes: $CORES"
echo "Submission directory: $SLURM_SUBMIT_DIR"
echo "Case directory: $CASE_DIR"
echo "========================================"

echo "MPI process distribution:"
mpirun -np $CORES --report-bindings hostname
if ( $status != 0 ) exit 1

echo "Generating mesh:"
blockMesh -case "$CASE_DIR"
if ( $status != 0 ) exit 1

echo "Checking mesh:"
checkMesh -case "$CASE_DIR"
if ( $status != 0 ) exit 1

echo "Decomposing mesh:"
decomposePar -case "$CASE_DIR"
if ( $status != 0 ) exit 1

echo "Running parallel simulation:"
mpirun -np $CORES --report-bindings \
    foamRun -case "$CASE_DIR" \
    -solver incompressibleFluid -parallel
if ( $status != 0 ) exit 1

echo "Reconstructing solution:"
reconstructPar -case "$CASE_DIR"
if ( $status != 0 ) exit 1

echo "========================================"
echo "OpenFOAM single-node parallel test: SUCCESS"
echo "========================================"

exit 0
