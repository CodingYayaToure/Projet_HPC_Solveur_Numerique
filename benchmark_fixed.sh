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

# Fonction pour extraire le temps de la version séquentielle
extract_seq_time() {
    echo "$1" | grep "Temps d'exécution:" | awk '{print $3}'
}

# Fonction pour extraire le temps de la version OpenMP
extract_omp_time() {
    echo "$1" | grep "Temps d'exécution total:" | awk '{print $4}'
}

# Tester différentes tailles
for SIZE in 256 512 1024; do
    echo ""
    echo "📐 Taille: ${SIZE}x${SIZE}"
    echo "-----------------"
    
    # Séquentiel
    echo "  Séquentiel en cours..."
    SEQ_OUT=$(./bin/heat_seq $SIZE 2>&1)
    SEQ_TIME=$(extract_seq_time "$SEQ_OUT")
    if [ ! -z "$SEQ_TIME" ]; then
        printf "  [OK] Séquentiel: %.4f s\n" $SEQ_TIME
    else
        echo "  [ERREUR] Impossible d'extraire le temps séquentiel"
        SEQ_TIME="0"
    fi
    
    # OpenMP avec différents nombres de threads
    for THREADS in 2 4; do
        export OMP_NUM_THREADS=$THREADS
        export OMP_DYNAMIC=FALSE
        
        echo "  OpenMP ($THREADS threads) en cours..."
        OMP_OUT=$(./bin/heat_omp $THREADS $SIZE 2>&1)
        OMP_TIME=$(extract_omp_time "$OMP_OUT")
        
        if [ ! -z "$OMP_TIME" ] && [ ! -z "$SEQ_TIME" ] && [ "$SEQ_TIME" != "0" ]; then
            SPEEDUP=$(echo "$SEQ_TIME / $OMP_TIME" | bc -l 2>/dev/null)
            if [ ! -z "$SPEEDUP" ]; then
                printf "  [OK] OpenMP %d threads: %.4f s (Speedup: %.2fx)\n" $THREADS $OMP_TIME $SPEEDUP
            else
                printf "  [OK] OpenMP %d threads: %.4f s\n" $THREADS $OMP_TIME
            fi
        else
            echo "  [ERREUR] OpenMP $THREADS threads: extraction échouée"
        fi
    done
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
    SEQ_TIME=$(./bin/heat_seq $SIZE 2>&1 | grep "Temps d'exécution:" | awk '{print $3}')
    OMP2_TIME=$(OMP_NUM_THREADS=2 ./bin/heat_omp 2 $SIZE 2>&1 | grep "Temps d'exécution total:" | awk '{print $4}')
    OMP4_TIME=$(OMP_NUM_THREADS=4 ./bin/heat_omp 4 $SIZE 2>&1 | grep "Temps d'exécution total:" | awk '{print $4}')
    
    if [ ! -z "$SEQ_TIME" ] && [ ! -z "$OMP4_TIME" ]; then
        SPEEDUP4=$(echo "$SEQ_TIME / $OMP4_TIME" | bc -l 2>/dev/null)
        if [ ! -z "$SPEEDUP4" ]; then
            printf "%-10s | %-12.4f | %-15.4f | %-15.4f | %.2fx\n" "${SIZE}x${SIZE}" $SEQ_TIME $OMP2_TIME $OMP4_TIME $SPEEDUP4
        else
            printf "%-10s | %-12.4f | %-15.4f | %-15.4f | N/A\n" "${SIZE}x${SIZE}" $SEQ_TIME $OMP2_TIME $OMP4_TIME
        fi
    fi
done

# Tester avec 8 threads si disponibles
echo ""
echo "🧵 Test avec 8 threads (si disponible):"
echo "-------------------------------------"
MAX_THREADS=$(nproc)
if [ $MAX_THREADS -ge 8 ]; then
    SIZE=512
    echo "Test avec grille ${SIZE}x${SIZE} sur 8 threads..."
    OMP8_TIME=$(OMP_NUM_THREADS=8 OMP_DYNAMIC=FALSE ./bin/heat_omp 8 $SIZE 2>&1 | grep "Temps d'exécution total:" | awk '{print $4}')
    SEQ_TIME=$(./bin/heat_seq $SIZE 2>&1 | grep "Temps d'exécution:" | awk '{print $3}')
    
    if [ ! -z "$OMP8_TIME" ] && [ ! -z "$SEQ_TIME" ]; then
        SPEEDUP8=$(echo "$SEQ_TIME / $OMP8_TIME" | bc -l)
        EFFICIENCY=$(echo "($SPEEDUP8 / 8) * 100" | bc -l)
        printf "  [OK] 8 threads: %.4f s\n" $OMP8_TIME
        printf "       Speedup: %.2fx | Efficacité: %.1f%%\n" $SPEEDUP8 $EFFICIENCY
    fi
else
    echo "  [INFO] Seulement $MAX_THREADS threads disponibles sur ce système"
fi

echo ""
echo "📈 Graphique de performance:"
echo "Pour générer un graphique, exécutez: python3 generate_plot.py"