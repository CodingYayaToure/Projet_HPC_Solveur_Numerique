// Solveur séquentiel de référence
#include "../common/heat_equation.h"
#include <iostream>
#include <fstream>
#include <cmath>

class SequentialSolver : public HeatSolver {
public:
    using HeatSolver::HeatSolver;
    
    void solve(int nsteps) override {
        for (int step = 0; step < nsteps; ++step) {
            // Mise à jour des bords (conditions limites)
            for (int i = 0; i < nx_; ++i) {
                u_old_[i][0] = u_[i][0];
                u_old_[i][ny_-1] = u_[i][ny_-1];
            }
            for (int j = 0; j < ny_; ++j) {
                u_old_[0][j] = u_[0][j];
                u_old_[nx_-1][j] = u_[nx_-1][j];
            }
            
            // Itération de Jacobi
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
            
            if (step % 100 == 0) {
                std::cout << "Step " << step << ", Error: " << compute_error() << std::endl;
            }
        }
    }
};

int main() {
    int nx = 512, ny = 512;
    double alpha = 0.1;
    double dt = 0.001;
    double dx = 0.01, dy = 0.01;
    int nsteps = 1000;
    
    SequentialSolver solver(nx, ny, alpha, dt, dx, dy);
    solver.initialize();
    
    auto start = std::chrono::high_resolution_clock::now();
    solver.solve(nsteps);
    auto end = std::chrono::high_resolution_clock::now();
    
    std::chrono::duration<double> elapsed = end - start;
    std::cout << "Temps d'exécution séquentiel: " << elapsed.count() << "s" << std::endl;
    
    solver.save_solution("data/output/solution_sequential.dat");
    return 0;
}
