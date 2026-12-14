# OpenFOAM

OpenFOAM is a free, open-source C++ toolbox used mainly for computational fluid dynamics (CFD) and continuum mechanics simulations.

[OpenFoam Website](https://www.openfoam.com/)

## Available versions

- 2306
```bash
module load OpenFOAM/v2306/default
```
- 11.0
```bash
module load OpenFOAM/11.0/default
```
- 12.0
```bash
module load OpenFOAM/12.0/default
```
- 14
```bash
module load GCC/15.2.0
module load OpenMPI/5.0.10
module load OpenFOAM/14-20261008
```

## Examples
### OpenFoam v2306

#### Preparation
* Go to your speed-scratch directory: `cd /speed-scratch/$USER`
* Start an interactive session with `salloc --mem=5G`
* Load OpenFoam module: `module load OpenFOAM/v2306/default`
* Copy the cavity tutorial: `cp -r $FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity/ .`
* Edit `cavity/system/decomposeParDict`: remove `coeffs` section and set `numberOfSubdomains 10;` and `method scotch;`
* Exit the salloc session

#### Execution
* From the `cavity` directory, run the script: 
```shell
sbatch --mem=10Gb -p ps openfoam-multinode.sh
```

### OpenFoam 14, single node, multiple CPUs

#### Preparation
* Create a folder and go to it: 
```shell
mkdir -p /speed-scratch/$USER/OpenFOAM-test/single-node
cd /speed-scratch/$USER/OpenFOAM-test/single-node
```
* Go to the folder: `cd /speed-scratch/$USER/OpenFOAM-test/single-node`
* Copy data from Tutorials: `cp -r /encs/pkg/EasyBuild/root/software/OpenFOAM/14-foss-2026.1-20261008/OpenFOAM-14/tutorials/incompressibleFluid/cavity .`
* Go to the folder `cavity`: `cd cavity`
* Copy file from this page `decomposeParDict` to `cavity/system` folder

#### Execution
* Go to the `cavity` directory and run the script: `sbatch -p pt openfoam14-single-node.sh`
