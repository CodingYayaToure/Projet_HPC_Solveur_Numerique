#!/bin/bash

echo "🧪 Tests de performance locaux"
echo "=============================="

# Test séquentiel
echo "1. Test séquentiel..."
START=$(date +%s.%N)
./bin/sequential_solver > /dev/null 2>&1
END=$(date +%s.%N)
SEQ_TIME=$(echo "$END - $START" | bc)
echo "   Temps séquentiel: ${SEQ_TIME}s"

# Test OpenMP avec différents nombres de threads
echo "2. Tests OpenMP..."
for threads in 1 2 4 8; do
    export OMP_NUM_THREADS=$threads
    START=$(date +%s.%N)
    ./bin/openmp_solver > /dev/null 2>&1
    END=$(date +%s.%N)
    OMP_TIME=$(echo "$END - $START" | bc)
    SPEEDUP=$(echo "scale=2; $SEQ_TIME / $OMP_TIME" | bc)
    echo "   Threads=${threads}: ${OMP_TIME}s (Accélération: ${SPEEDUP}x)"
done

echo "✅ Tests terminés !"
