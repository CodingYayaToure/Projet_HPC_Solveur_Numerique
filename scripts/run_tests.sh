#!/bin/bash

echo "🧪 TEST COMPLET - SOLVEUR DE CHALEUR 2D"
echo "========================================"

# Configuration
mkdir -p bin data/output results/figures

# Compilation
echo "📦 Compilation des versions..."
echo "  - Version séquentielle..."
g++ -O3 -march=native -std=c++17 -o bin/heat2d_seq src/sequential/heat2d_seq.cpp
echo "  - Version OpenMP optimisée..."
g++ -O3 -march=native -std=c++17 -fopenmp -o bin/heat2d_omp_opt src/openmp/heat2d_omp_optimized.cpp

echo ""
echo "🚀 Exécution des benchmarks"
echo "==========================="

# Variables pour stocker les résultats
declare -A results

# Tester différentes tailles
for SIZE in 256 512 1024; do
    echo ""
    echo "📐 Grille ${SIZE}x${SIZE}"
    echo "-----------------"
    
    # Séquentiel
    echo "  Séquentiel..."
    SEQ_OUT=$(./bin/heat2d_seq $SIZE 500 2>&1)
    SEQ_TIME=$(echo "$SEQ_OUT" | grep "Temps" | grep -oE '[0-9]+\.[0-9]+')
    printf "    Temps: %.4f s\n" $SEQ_TIME
    results["${SIZE}_seq"]=$SEQ_TIME
    
    # OpenMP 2 threads
    echo "  OpenMP (2 threads)..."
    OMP2_OUT=$(OMP_NUM_THREADS=2 OMP_DYNAMIC=FALSE ./bin/heat2d_omp_opt 2 $SIZE 500 2>&1)
    OMP2_TIME=$(echo "$OMP2_OUT" | grep "Temps" | grep -oE '[0-9]+\.[0-9]+')
    SPEEDUP2=$(echo "$SEQ_TIME / $OMP2_TIME" | bc -l)
    printf "    Temps: %.4f s | Speedup: %.2fx\n" $OMP2_TIME $SPEEDUP2
    results["${SIZE}_omp2"]=$OMP2_TIME
    results["${SIZE}_speedup2"]=$SPEEDUP2
    
    # OpenMP 4 threads
    echo "  OpenMP (4 threads)..."
    OMP4_OUT=$(OMP_NUM_THREADS=4 OMP_DYNAMIC=FALSE OMP_PROC_BIND=TRUE ./bin/heat2d_omp_opt 4 $SIZE 500 2>&1)
    OMP4_TIME=$(echo "$OMP4_OUT" | grep "Temps" | grep -oE '[0-9]+\.[0-9]+')
    SPEEDUP4=$(echo "$SEQ_TIME / $OMP4_TIME" | bc -l)
    EFFICIENCY=$(echo "($SPEEDUP4 / 4) * 100" | bc -l)
    printf "    Temps: %.4f s | Speedup: %.2fx | Efficacité: %.1f%%\n" $OMP4_TIME $SPEEDUP4 $EFFICIENCY
    results["${SIZE}_omp4"]=$OMP4_TIME
    results["${SIZE}_speedup4"]=$SPEEDUP4
done

# Générer le rapport
echo ""
echo "📊 RAPPORT DE PERFORMANCE"
echo "=========================="
echo "+------------+------------+------------+------------+------------+------------+"
echo "| Taille     | Séquentiel | 2 threads  | 4 threads  | Speedup 2T | Speedup 4T |"
echo "+------------+------------+------------+------------+------------+------------+"

for SIZE in 256 512 1024; do
    SEQ=${results["${SIZE}_seq"]}
    OMP2=${results["${SIZE}_omp2"]}
    OMP4=${results["${SIZE}_omp4"]}
    SP2=${results["${SIZE}_speedup2"]}
    SP4=${results["${SIZE}_speedup4"]}
    
    printf "| %-10s | %-10.4f | %-10.4f | %-10.4f | %-10.2f | %-10.2f |\n" \
        "${SIZE}x${SIZE}" $SEQ $OMP2 $OMP4 $SP2 $SP4
done

echo "+------------+------------+------------+------------+------------+------------+"

# Sauvegarder les résultats
cat > results/benchmark_summary.csv << CSV
Taille,Séquentiel(s),2_threads(s),4_threads(s),Speedup_2T,Speedup_4T
256x256,${results["256_seq"]},${results["256_omp2"]},${results["256_omp4"]},${results["256_speedup2"]},${results["256_speedup4"]}
512x512,${results["512_seq"]},${results["512_omp2"]},${results["512_omp4"]},${results["512_speedup2"]},${results["512_speedup4"]}
1024x1024,${results["1024_seq"]},${results["1024_omp2"]},${results["1024_omp4"]},${results["1024_speedup2"]},${results["1024_speedup4"]}
CSV

echo ""
echo "✅ Benchmark terminé !"
echo "📁 Résultats sauvegardés dans :"
echo "   - results/benchmark_summary.csv"
echo ""
echo "📈 Pour générer les graphiques :"
echo "   python3 scripts/plot_results.py"
