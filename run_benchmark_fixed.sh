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
if [ $? -eq 0 ]; then 
    echo "    [OK]"
else 
    echo "    [ERREUR]"
    exit 1
fi

# Version séquentielle alternative
echo "  - Version séquentielle..."
g++ -O3 -march=native -std=c++17 -o bin/heat_seq src/sequential/simple_seq_fixed.cpp 2>/dev/null
if [ $? -eq 0 ]; then 
    echo "    [OK]"
else 
    echo "    [ERREUR]"
    exit 1
fi

echo ""
echo "🚀 Exécution des tests"
echo "======================"

# Tester différentes tailles
for SIZE in 256 512 1024; do
    echo ""
    echo "📐 Taille: ${SIZE}x${SIZE}"
    echo "-----------------"
    
    # Séquentiel - méthode robuste pour extraire le temps
    echo "  Séquentiel en cours..."
    SEQ_OUT=$(./bin/heat_seq $SIZE 2>&1)
    # Extraire le temps (format: "Temps d'exécution: X secondes")
    SEQ_TIME=$(echo "$SEQ_OUT" | grep "Temps d'exécution:" | grep -oE '[0-9]+\.[0-9]+')
    if [ ! -z "$SEQ_TIME" ]; then
        printf "  [OK] Séquentiel: %.4f s\n" $SEQ_TIME
    else
        echo "  [ERREUR] Impossible d'extraire le temps séquentiel"
        SEQ_TIME="0"
    fi
    
    # OpenMP avec 2 threads
    echo "  OpenMP (2 threads) en cours..."
    export OMP_NUM_THREADS=2
    export OMP_DYNAMIC=FALSE
    OMP2_OUT=$(./bin/heat_omp 2 $SIZE 2>&1)
    OMP2_TIME=$(echo "$OMP2_OUT" | grep "Temps d'exécution total:" | grep -oE '[0-9]+\.[0-9]+')
    
    if [ ! -z "$OMP2_TIME" ] && [ ! -z "$SEQ_TIME" ] && [ "$SEQ_TIME" != "0" ]; then
        SPEEDUP2=$(echo "$SEQ_TIME / $OMP2_TIME" | bc -l 2>/dev/null)
        if [ ! -z "$SPEEDUP2" ]; then
            printf "  [OK] OpenMP 2 threads: %.4f s (Speedup: %.2fx)\n" $OMP2_TIME $SPEEDUP2
        else
            printf "  [OK] OpenMP 2 threads: %.4f s\n" $OMP2_TIME
        fi
    else
        echo "  [ERREUR] OpenMP 2 threads: extraction échouée"
    fi
    
    # OpenMP avec 4 threads
    echo "  OpenMP (4 threads) en cours..."
    export OMP_NUM_THREADS=4
    export OMP_DYNAMIC=FALSE
    export OMP_PROC_BIND=TRUE
    OMP4_OUT=$(./bin/heat_omp 4 $SIZE 2>&1)
    OMP4_TIME=$(echo "$OMP4_OUT" | grep "Temps d'exécution total:" | grep -oE '[0-9]+\.[0-9]+')
    
    if [ ! -z "$OMP4_TIME" ] && [ ! -z "$SEQ_TIME" ] && [ "$SEQ_TIME" != "0" ]; then
        SPEEDUP4=$(echo "$SEQ_TIME / $OMP4_TIME" | bc -l 2>/dev/null)
        if [ ! -z "$SPEEDUP4" ]; then
            printf "  [OK] OpenMP 4 threads: %.4f s (Speedup: %.2fx)\n" $OMP4_TIME $SPEEDUP4
        else
            printf "  [OK] OpenMP 4 threads: %.4f s\n" $OMP4_TIME
        fi
    else
        echo "  [ERREUR] OpenMP 4 threads: extraction échouée"
    fi
done

echo ""
echo "✅ Benchmark terminé avec succès !"

# Créer un tableau récapitulatif
echo ""
echo "📊 RÉCAPITULATIF DES PERFORMANCES"
echo "================================="
printf "%-10s | %-12s | %-15s | %-15s | %s\n" "Taille" "Séquentiel" "OMP 2 threads" "OMP 4 threads" "Speedup (4T)"
echo "---------------------------------------------------------------------"

for SIZE in 256 512 1024; do
    # Exécuter et mesurer
    SEQ_OUT=$(./bin/heat_seq $SIZE 2>&1)
    SEQ_TIME=$(echo "$SEQ_OUT" | grep "Temps d'exécution:" | grep -oE '[0-9]+\.[0-9]+')
    
    OMP2_OUT=$(OMP_NUM_THREADS=2 OMP_DYNAMIC=FALSE ./bin/heat_omp 2 $SIZE 2>&1)
    OMP2_TIME=$(echo "$OMP2_OUT" | grep "Temps d'exécution total:" | grep -oE '[0-9]+\.[0-9]+')
    
    OMP4_OUT=$(OMP_NUM_THREADS=4 OMP_DYNAMIC=FALSE OMP_PROC_BIND=TRUE ./bin/heat_omp 4 $SIZE 2>&1)
    OMP4_TIME=$(echo "$OMP4_OUT" | grep "Temps d'exécution total:" | grep -oE '[0-9]+\.[0-9]+')
    
    if [ ! -z "$SEQ_TIME" ] && [ ! -z "$OMP4_TIME" ]; then
        SPEEDUP4=$(echo "$SEQ_TIME / $OMP4_TIME" | bc -l 2>/dev/null)
        if [ ! -z "$SPEEDUP4" ]; then
            printf "%-10s | %-12.4f | %-15.4f | %-15.4f | %.2fx\n" "${SIZE}x${SIZE}" $SEQ_TIME $OMP2_TIME $OMP4_TIME $SPEEDUP4
        else
            printf "%-10s | %-12.4f | %-15.4f | %-15.4f | N/A\n" "${SIZE}x${SIZE}" $SEQ_TIME $OMP2_TIME $OMP4_TIME
        fi
    fi
done

echo ""
echo "📈 Pour générer un graphique détaillé, exécutez:"
echo "   python3 generate_plot.py"
