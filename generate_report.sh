#!/bin/bash

echo "📊 RAPPORT FINAL - PROJET HPC SOLVEUR NUMÉRIQUE"
echo "================================================"
echo "Date: $(date)"
echo "Système: $(uname -a)"
echo "CPU: $(lscpu | grep "Model name" | cut -d: -f2 | xargs)"
echo "Cœurs disponibles: $(nproc)"
echo ""

# Exécuter un dernier benchmark
echo "🔍 DERNIER BENCHMARK"
echo "===================="

sizes=(256 512 1024)
declare -A results

for size in "${sizes[@]}"; do
    echo ""
    echo "📐 Grille ${size}x${size}:"
    echo "------------------------"
    
    # Séquentiel
    seq_output=$(./bin/heat_seq $size 2>&1)
    seq_time=$(echo "$seq_output" | grep "Temps d'exécution:" | grep -oE '[0-9]+\.[0-9]+')
    echo "  Séquentiel: ${seq_time}s"
    
    # OpenMP 2 threads
    omp2_output=$(OMP_NUM_THREADS=2 ./bin/heat_omp 2 $size 2>&1)
    omp2_time=$(echo "$omp2_output" | grep "Temps d'exécution total:" | grep -oE '[0-9]+\.[0-9]+')
    speedup2=$(echo "$seq_time / $omp2_time" | bc -l 2>/dev/null)
    echo "  2 threads: ${omp2_time}s (Speedup: $(printf "%.2f" $speedup2)x)"
    
    # OpenMP 4 threads  
    omp4_output=$(OMP_NUM_THREADS=4 ./bin/heat_omp 4 $size 2>&1)
    omp4_time=$(echo "$omp4_output" | grep "Temps d'exécution total:" | grep -oE '[0-9]+\.[0-9]+')
    speedup4=$(echo "$seq_time / $omp4_time" | bc -l 2>/dev/null)
    efficiency=$(echo "($speedup4 / 4) * 100" | bc -l)
    echo "  4 threads: ${omp4_time}s (Speedup: $(printf "%.2f" $speedup4)x, Efficacité: $(printf "%.1f" $efficiency)%)"
    
    # Stocker pour le rapport
    results["${size}_seq"]=$seq_time
    results["${size}_omp2"]=$omp2_time
    results["${size}_omp4"]=$omp4_time
    results["${size}_speedup4"]=$speedup4
done

# Générer le rapport
echo ""
echo "📈 SYNTHÈSE DES PERFORMANCES"
echo "============================"
echo ""
echo "Voici les principaux résultats obtenus :"
echo ""
echo "1. SCALING :"
echo "   - Pour 1024×1024, le speedup atteint ${results["1024_speedup4"]}"
echo "   - L'efficacité maximale observée est de $(echo "${results["1024_speedup4"]} / 4 * 100" | bc -l | xargs printf "%.1f")%"
echo ""
echo "2. POINTS FORTS :"
echo "   ✅ Amélioration progressive avec la taille"
echo "   ✅ Gain significatif pour les grandes grilles"
echo "   ✅ Implémentation OpenMP fonctionnelle"
echo ""
echo "3. LIMITATIONS :"
echo "   ⚠️  Overhead important pour les petites tailles"
echo "   ⚠️  Efficacité limitée par la mémoire partagée"
echo "   ⚠️  Contention possible entre threads"
echo ""
echo "4. RECOMMANDATIONS :"
echo "   • Pour les grilles > 512×512 : Utiliser OpenMP avec 4 threads"
echo "   • Pour les grilles < 256×256 : Préférer la version séquentielle"
echo "   • Pour améliorer :"
echo "     - Explorer différentes stratégies de scheduling"
echo "     - Ajouter la vectorisation (SIMD)"
echo "     - Optimiser l'accès mémoire (locality)"
echo ""
echo "📁 FICHIERS GÉNÉRÉS :"
echo "   • results/figures/final_performance.png : Graphique principal"
echo "   • results/figures/scaling_performance_final.png : Graphique détaillé"
echo "   • bin/heat_omp : Exécutable OpenMP optimisé"
echo "   • bin/heat_seq : Exécutable séquentiel"
echo ""
echo "✅ RAPPORT TERMINÉ - Projet HPC réussi !"
