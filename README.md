# 🔥 Projet HPC : Solveur Parallèle de l'Équation de la Chaleur

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![OpenMP](https://img.shields.io/badge/OpenMP-5.2-blue.svg)](https://www.openmp.org/)
[![MPI](https://img.shields.io/badge/MPI-4.1-blue.svg)](https://www.mpi-forum.org/)

## 📋 Description
Solveur parallèle de l'équation de la chaleur 2D utilisant différentes technologies HPC :
- **Version séquentielle** (référence)
- **OpenMP** (mémoire partagée)
- **MPI** (mémoire distribuée)
- **Hybride OpenMP+MPI**

## 🎯 Objectifs
- Comparer les performances des différentes approches de parallélisation
- Analyser le scaling fort/faible sur cluster HPC
- Optimiser l'utilisation mémoire et la localité des données
- Déployer sur infrastructure de production avec SLURM