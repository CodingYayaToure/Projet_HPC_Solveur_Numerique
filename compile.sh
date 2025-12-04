#!/bin/bash

echo "🔨 Compilation des solveurs..."
echo "=============================="

# Créer le dossier bin
mkdir -p bin

# 1. Version séquentielle
echo "1. Compilation version séquentielle..."
g++ -O3 -march=native -std=c++17 -o bin/sequential_solver src/sequential/sequential_solver.cpp

# 2. Version OpenMP
echo "2. Compilation version OpenMP..."
g++ -O3 -march=native -std=c++17 -fopenmp -o bin/openmp_solver src/openmp/openmp_solver.cpp

# 3. Version MPI
echo "3. Compilation version MPI..."
mpic++ -O3 -march=native -std=c++17 -o bin/mpi_solver src/mpi/mpi_solver.cpp 2>/dev/null || echo "⚠️ MPI non disponible ou erreur de compilation"

echo "✅ Compilation terminée !"
echo ""
echo "📋 Pour exécuter :"
echo "  Séquentiel : ./bin/sequential_solver"
echo "  OpenMP     : OMP_NUM_THREADS=4 ./bin/openmp_solver"
echo "  MPI        : mpirun -np 2 --oversubscribe ./bin/mpi_solver"
