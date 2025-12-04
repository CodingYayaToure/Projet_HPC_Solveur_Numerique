#!/bin/bash

echo "🔥 Benchmark Final"
echo "================="

# Créer les répertoires
mkdir -p bin data/output results/figures

# 1. Compiler les versions
echo "📦 Compilation..."

# Version OpenMP
echo "  - Version OpenMP..."
g++ -O3 -march=native -std=c++17 -fopenmp -o bin/heat_omp src/openmp/simple_openmp_optimized.cpp 2>/dev/null
if [ $? -eq 0 ]; then echo "    ✅ OK"; else echo "    ❌ Erreur"; fi

# Version séquentielle alternative
echo "  - Version séquentielle..."
g++ -O3 -march=native -std=c++17 -o bin/heat_seq src/sequential/simple_seq_fixed.cpp 2>/dev/null
if [ $? -eq 0 ]; then echo "    ✅ OK"; else echo "    ❌ Erreur"; fi

echo ""
echo "🚀 Exécution des tests"
echo "======================"

# Fonction pour extraire le temps
extract_time() {
    echo "$1" | grep -E "(Temps d'exécution|Temps d'exécution total:)" | tail -1 | awk '{print $NF}'
}

# Tester différentes tailles
for SIZE in 256 512 1024; do
    echo ""
    echo "📐 Taille: ${SIZE}x${SIZE}"
    echo "-----------------"
    
    # Séquentiel
    SEQ_OUT=$(./bin/heat_seq $SIZE 2>&1)
    SEQ_TIME=$(extract_time "$SEQ_OUT")
    echo "Séquentiel: $SEQ_TIME s"
    
    # OpenMP avec différents nombres de threads
    for THREADS in 2 4; do
        export OMP_NUM_THREADS=$THREADS
        export OMP_DYNAMIC=FALSE
        
        OMP_OUT=$(./bin/heat_omp $THREADS $SIZE 2>&1)
        OMP_TIME=$(echo "$OMP_OUT" | grep "Temps d'exécution total:" | awk '{print $4}')
        
        if [ ! -z "$OMP_TIME" ] && [ ! -z "$SEQ_TIME" ]; then
            SPEEDUP=$(echo "$SEQ_TIME / $OMP_TIME" | bc -l 2>/dev/null || echo "0")
            printf "OpenMP %d threads: %.4f s (Speedup: %.2fx)\n" $THREADS $OMP_TIME $SPEEDUP
        else
            echo "OpenMP $THREADS threads: Erreur"
        fi
    done
done

echo ""
echo "✅ Benchmark terminé"
