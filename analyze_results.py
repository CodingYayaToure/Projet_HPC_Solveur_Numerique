#!/usr/bin/env python3
import subprocess
import matplotlib.pyplot as plt
import numpy as np

def run_test(executable, threads, size):
    """Exécute un test et retourne le temps d'exécution"""
    cmd = executable
    env = {'OMP_NUM_THREADS': str(threads), 'OMP_DYNAMIC': 'FALSE'}
    
    if 'omp' in executable:
        cmd = f"{executable} {threads} {size}"
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True, env=env)
        # Chercher le temps dans la sortie
        for line in result.stdout.split('\n'):
            if 'Temps d\'exécution total:' in line:
                return float(line.split(':')[1].split()[0])
    else:
        cmd = f"{executable} {size}"
        result = subprocess.run(cmd, shell=True, capture_output=True, text=True)
        for line in result.stdout.split('\n'):
            if 'Temps d\'exécution:' in line:
                return float(line.split(':')[1].split()[0])
    return 0

def main():
    print("[OK] Génération du graphique de performance")
    print("=" * 50)
    
    sizes = [256, 512, 1024]
    threads_list = [1, 2, 4]
    
    results = {}
    
    # Collecter les données
    for size in sizes:
        print(f"🔍 Test de la taille {size}x{size}...")
        results[size] = {}
        
        # Séquentiel
        time_seq = run_test('./bin/heat_seq', 1, size)
        results[size][1] = time_seq
        
        # OpenMP 2 threads
        time_omp2 = run_test('./bin/heat_omp', 2, size)
        results[size][2] = time_omp2
        
        # OpenMP 4 threads
        time_omp4 = run_test('./bin/heat_omp', 4, size)
        results[size][4] = time_omp4
    
    # Créer le graphique
    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 6))
    
    # Graphique 1: Temps d'exécution
    colors = ['#2E86AB', '#A23B72', '#F18F01']
    markers = ['o', 's', '^']
    
    for idx, threads in enumerate(threads_list):
        times = [results[size][threads] for size in sizes]
        label = 'Séquentiel' if threads == 1 else f'{threads} threads'
        ax1.plot(sizes, times, marker=markers[idx], color=colors[idx], 
                label=label, linewidth=2, markersize=8)
    
    ax1.set_xlabel('Taille de la grille (N)', fontsize=12)
    ax1.set_ylabel('Temps d\'exécution (s)', fontsize=12)
    ax1.set_title('Temps d\'exécution vs Taille de grille', fontsize=14, fontweight='bold')
    ax1.grid(True, alpha=0.3, linestyle='--')
    ax1.legend(fontsize=11)
    ax1.tick_params(labelsize=11)
    
    # Graphique 2: Speedup
    for idx, threads in enumerate([2, 4]):
        if threads in threads_list:
            speedups = []
            for size in sizes:
                if results[size][1] > 0 and results[size][threads] > 0:
                    speedup = results[size][1] / results[size][threads]
                    speedups.append(speedup)
                else:
                    speedups.append(0)
            
            ax2.plot(sizes, speedups, marker=markers[idx+1], color=colors[idx+1], 
                    label=f'{threads} threads', linewidth=2, markersize=8)
    
    # Ligne idéale
    ax2.axhline(y=2, color='gray', linestyle='--', alpha=0.5, label='Idéal 2x')
    ax2.axhline(y=4, color='gray', linestyle=':', alpha=0.5, label='Idéal 4x')
    
    ax2.set_xlabel('Taille de la grille (N)', fontsize=12)
    ax2.set_ylabel('Speedup', fontsize=12)
    ax2.set_title('Speedup vs Taille de grille', fontsize=14, fontweight='bold')
    ax2.grid(True, alpha=0.3, linestyle='--')
    ax2.legend(fontsize=11)
    ax2.tick_params(labelsize=11)
    
    # Ajouter des valeurs sur les points
    for size in sizes:
        for threads in threads_list:
            time_val = results[size][threads]
            if time_val > 0:
                ax1.text(size, time_val*1.05, f'{time_val:.3f}s', 
                        ha='center', va='bottom', fontsize=9, alpha=0.7)
    
    plt.tight_layout()
    
    # Sauvegarder
    plt.savefig('results/figures/final_performance.png', dpi=300, bbox_inches='tight')
    print("\n[OK] Graphique sauvegardé: results/figures/final_performance.png")
    
    # Afficher un tableau récapitulatif
    print("\n[OK] TABLEAU RÉCAPITULATIF")
    print("=" * 70)
    print(f"{'Taille':<12} | {'Séquentiel':<12} | {'2 threads':<12} | {'4 threads':<12} | {'Speedup 4T':<10} | {'Efficacité':<10}")
    print("-" * 70)
    
    for size in sizes:
        seq = results[size][1]
        omp2 = results[size][2]
        omp4 = results[size][4]
        
        if seq > 0 and omp4 > 0:
            speedup = seq / omp4
            efficiency = (speedup / 4) * 100
            print(f"{size}x{size:<8} | {seq:<11.4f}s | {omp2:<11.4f}s | {omp4:<11.4f}s | {speedup:<9.2f}x | {efficiency:<9.1f}%")
    
    print("=" * 70)

if __name__ == "__main__":
    main()