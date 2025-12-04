#!/bin/bash
echo "🔍 Vérification des formats de sortie"
echo "====================================="

echo "1. Version séquentielle (256x256):"
echo "---------------------------------"
./bin/heat_seq 256 2>&1 | tail -10

echo ""
echo "2. Version OpenMP 2 threads (256x256):"
echo "-------------------------------------"
OMP_NUM_THREADS=2 ./bin/heat_omp 2 256 2>&1 | tail -10

echo ""
echo "3. Version OpenMP 4 threads (256x256):"
echo "-------------------------------------"
OMP_NUM_THREADS=4 ./bin/heat_omp 4 256 2>&1 | tail -10
