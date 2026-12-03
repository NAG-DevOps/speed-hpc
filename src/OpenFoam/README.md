# Introduction

Free, open-source C++ software toolbox used mainly for computational fluid dynamics (CFD) and continuum mechanics simulations.

[OpenFoam Website](https://www.openfoam.com/)

## Modules required to load OpenFoam

Versions: 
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

## Instructions to run examples 
### OpenFoam v2306

#### Preparation
* Go to your speed-scratch directory: `cd /speed-scratch/$USER`
* Open a salloc session
* Load OpenFoam module: `module load OpenFOAM/v2306/default`
* Copy the cavity example to your speed-scratch space: `cp -r $FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity/ .`
* Modify cavity/system/decomposeParDict: Remove coeffs section and modify the following: numberOfSubdomains 10; method scotch;
* Exit the salloc session

#### Execution
* Go to the `cavity` directory and run the script: `sbatch --mem=10Gb -pps --constraint=el9 openfoam-multinode.sh`

### OpenFoam 14

#### Multi-cpu, single node
* Folder creation: `mkdir -p /speed-scratch/$USER/OpenFOAM-test/single-node`
* Go to the folder: `cd /speed-scratch/carlos/OpenFOAM-test/single-node`
* Copy data from Tutorials: `cp -r /encs/pkg/EasyBuild/root/software/OpenFOAM/14-foss-2026.1-20261008/OpenFOAM-14/tutorials/incompressibleFluid/cavity .`
* Go to the folder `cavity`: `cd cavity`
* Copy file from this page `decomposeParDict` to `cavity/system` folder

#### Execution
* Go to the `cavity` directory and run the script: `sbatch -p pt openfoam14-single-node.sh`
