#!/bin/bash
# Script de compilation des différentes versions

echo "🔨 Compilation des solveurs..."
echo "=============================="

# Compilateur C++
CXX=g++
CXXFLAGS="-O3 -march=native -std=c++17"

# Version séquentielle
echo "1. Compilation version séquentielle..."
$CXX $CXXFLAGS -o bin/sequential_solver src/sequential/sequential_solver.cpp

# Version OpenMP
echo "2. Compilation version OpenMP..."
$CXX $CXXFLAGS -fopenmp -o bin/openmp_solver src/openmp/openmp_solver.cpp

# Version MPI
echo "3. Compilation version MPI..."
mpicxx $CXXFLAGS -o bin/mpi_solver src/mpi/mpi_solver.cpp

echo "✅ Compilation terminée !"
echo "Exécutables dans le dossier bin/"
