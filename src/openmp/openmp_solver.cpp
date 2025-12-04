// Solveur OpenMP (parallélisme mémoire partagée)
#include "../common/heat_equation.h"
#include <iostream>
#include <fstream>
#include <cmath>
#include <omp.h>

class OpenMPSolver : public HeatSolver {
public:
    using HeatSolver::HeatSolver;
    
    void solve(int nsteps) override {
        for (int step = 0; step < nsteps; ++step) {
            // Parallélisation des boucles avec OpenMP
            #pragma omp parallel for collapse(2)
            for (int i = 0; i < nx_; ++i) {
                for (int j = 0; j < ny_; ++j) {
                    // Conditions aux limites
                    if (i == 0 || i == nx_-1 || j == 0 || j == ny_-1) {
                        u_old_[i][j] = u_[i][j];
                    }
                }
            }
            
            // Itération de Jacobi parallélisée
            #pragma omp parallel for collapse(2)
            for (int i = 1; i < nx_-1; ++i) {
                for (int j = 1; j < ny_-1; ++j) {
                    u_[i][j] = u_old_[i][j] + alpha_ * dt_ * (
                        (u_old_[i+1][j] - 2*u_old_[i][j] + u_old_[i-1][j]) / (dx_*dx_) +
                        (u_old_[i][j+1] - 2*u_old_[i][j] + u_old_[i][j-1]) / (dy_*dy_)
                    );
                }
            }
            
            // Échange des tableaux
            std::swap(u_, u_old_);
            
            if (step % 100 == 0 && omp_get_thread_num() == 0) {
                #pragma omp master
                std::cout << "Step " << step << ", Error: " << compute_error() 
                         << " (Threads: " << omp_get_num_threads() << ")" << std::endl;
            }
        }
    }
};

int main(int argc, char* argv[]) {
    int num_threads = 4;
    if (argc > 1) num_threads = std::atoi(argv[1]);
    
    omp_set_num_threads(num_threads);
    
    int nx = 1024, ny = 1024;
    double alpha = 0.1;
    double dt = 0.001;
    double dx = 0.01, dy = 0.01;
    int nsteps = 1000;
    
    OpenMPSolver solver(nx, ny, alpha, dt, dx, dy);
    solver.initialize();
    
    double start = omp_get_wtime();
    solver.solve(nsteps);
    double end = omp_get_wtime();
    
    std::cout << "Temps d'exécution OpenMP (" << num_threads << " threads): " 
              << (end - start) << "s" << std::endl;
    
    solver.save_solution("data/output/solution_openmp.dat");
    return 0;
}
