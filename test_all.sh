#!/bin/bash

echo "🧪 TEST COMPLET DES SOLVEURS"
echo "============================"

# Créer les dossiers nécessaires
mkdir -p bin data/output results/benchmarks

# Compiler les versions simples
echo "🔨 Compilation des versions simples..."
g++ -O3 -march=native -std=c++17 -o bin/seq_simple src/sequential/simple_sequential.cpp
g++ -O3 -march=native -std=c++17 -fopenmp -o bin/omp_simple src/openmp/simple_openmp.cpp 2>/dev/null || echo "OpenMP non disponible"

# Tester la version séquentielle
echo ""
echo "1. TEST SÉQUENTIEL"
time ./bin/seq_simple

# Tester OpenMP si disponible
if [ -f ./bin/omp_simple ]; then
    echo ""
    echo "2. TEST OPENMP (2 threads)"
    export OMP_NUM_THREADS=2
    time ./bin/omp_simple
    
    echo ""
    echo "3. TEST OPENMP (4 threads)"
    export OMP_NUM_THREADS=4
    time ./bin/omp_simple
fi

# Vérifier les résultats
echo ""
echo "📊 VÉRIFICATION DES RÉSULTATS"
ls -la data/output/
echo ""
echo "📈 TAILLE DES FICHIERS DE SORTIE"
du -sh data/output/*

echo ""
echo "✅ TESTS TERMINÉS"
