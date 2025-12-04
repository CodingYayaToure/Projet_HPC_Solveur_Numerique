#!/bin/bash

echo "🚀 Test simple - Solveur de chaleur 2D"
echo "====================================="

# Taille de grille
SIZE=256
echo "Taille: ${SIZE}x${SIZE}"

echo ""
echo "1. Version séquentielle:"
echo "------------------------"
./bin/heat_sequential $SIZE 2>&1 | tail -5

echo ""
echo "2. Version OpenMP (2 threads):"
echo "------------------------------"
OMP_NUM_THREADS=2 OMP_DYNAMIC=FALSE ./bin/heat_omp_optimized 2 $SIZE 2>&1 | tail -6

echo ""
echo "3. Version OpenMP (4 threads):"
echo "------------------------------"
OMP_NUM_THREADS=4 OMP_DYNAMIC=FALSE OMP_PROC_BIND=TRUE ./bin/heat_omp_optimized 4 $SIZE 2>&1 | tail -6

echo ""
echo "📈 Calcul des speedups:"
echo "======================"

# Extraire les temps
SEQ_TIME=$(./bin/heat_sequential $SIZE 2>&1 | grep "Temps d'exécution" | awk '{print $NF}')
OMP2_TIME=$(OMP_NUM_THREADS=2 ./bin/heat_omp_optimized 2 $SIZE 2>&1 | grep "Temps d'exécution total:" | awk '{print $4}')
OMP4_TIME=$(OMP_NUM_THREADS=4 ./bin/heat_omp_optimized 4 $SIZE 2>&1 | grep "Temps d'exécution total:" | awk '{print $4}')

echo "Séquentiel: $SEQ_TIME s"
if [ ! -z "$OMP2_TIME" ]; then
    SPEEDUP2=$(echo "$SEQ_TIME / $OMP2_TIME" | bc -l)
    printf "OpenMP 2 threads: %.4f s (Speedup: %.2f)\n" $OMP2_TIME $SPEEDUP2
fi
if [ ! -z "$OMP4_TIME" ]; then
    SPEEDUP4=$(echo "$SEQ_TIME / $OMP4_TIME" | bc -l)
    printf "OpenMP 4 threads: %.4f s (Speedup: %.2f)\n" $OMP4_TIME $SPEEDUP4
fi
