# OpenFOAM

OpenFOAM is a free, open-source C++ toolbox used mainly for computational fluid dynamics (CFD) and continuum mechanics simulations.

[OpenFOAM website](https://www.openfoam.com/)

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
### OpenFOAM v2306

#### Preparation
* Go to your speed-scratch directory: `cd /speed-scratch/$USER`
* Start an interactive session with `salloc --mem=5G`
* Load OpenFOAM module: `module load OpenFOAM/v2306/default`
* Copy the cavity tutorial: `cp -r $FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity/ .`
* Edit `cavity/system/decomposeParDict`: remove `coeffs` section and set `numberOfSubdomains 10;` and `method scotch;`
* Exit the salloc session

#### Execution
* From the `cavity` directory, run the script: 
```shell
sbatch --mem=10Gb -p ps --constraint=el9 openfoam-multinode.sh
```

### OpenFOAM 14, single node, multiple CPUs

#### Preparation
* Create a folder and go to it: 
```shell
mkdir -p /speed-scratch/$USER/OpenFOAM-test/single-node
cd /speed-scratch/$USER/OpenFOAM-test/single-node
```
* Copy the cavity tutorial: `cp -r /encs/pkg/EasyBuild/root/software/OpenFOAM/14-foss-2026.1-20261008/OpenFOAM-14/tutorials/incompressibleFluid/cavity .`
* Copy `decomposeParDict` from this folder into `cavity/system/`

#### Execution
* From the `cavity` directory, run the script: 
```shell
sbatch -p pt openfoam14-single-node.sh
```
