#!/bin/bash
#SBATCH --job-name=openmp_heat
#SBATCH --output=results/benchmarks/openmp_%j.out
#SBATCH --error=results/benchmarks/openmp_%j.err
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=4G

# Charger les modules
module purge
module load gcc/11.2.0 openmpi/4.1.1

# Variables
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
export OMP_PROC_BIND=true
export OMP_PLACES=cores

# Exécution
echo "Début de l'exécution OpenMP avec $OMP_NUM_THREADS threads"
date

./bin/openmp_solver $OMP_NUM_THREADS

echo "Fin de l'exécution"
date
