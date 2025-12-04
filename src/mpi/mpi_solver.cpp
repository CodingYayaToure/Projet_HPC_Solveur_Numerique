// Solveur MPI (parallélisme mémoire distribuée)
#include "../common/heat_equation.h"
#include <iostream>
#include <fstream>
#include <cmath>
#include <mpi.h>

class MPISolver : public HeatSolver {
public:
    MPISolver(int nx, int ny, double alpha, double dt, double dx, double dy, 
              int rank, int size, int local_nx, int local_ny)
        : HeatSolver(nx, ny, alpha, dt, dx, dy), 
          rank_(rank), size_(size), local_nx_(local_nx), local_ny_(local_ny) {
        // Redimensionner pour la partie locale
        u_.resize(local_nx_);
        u_old_.resize(local_nx_);
        for (int i = 0; i < local_nx_; ++i) {
            u_[i].resize(local_ny_);
            u_old_[i].resize(local_ny_);
        }
    }
    
    void solve(int nsteps) override {
        for (int step = 0; step < nsteps; ++step) {
            // Échanger les bords avec les processus voisins (à implémenter)
            exchange_boundaries();
            
            // Itération locale (similaire à séquentiel)
            for (int i = 1; i < local_nx_-1; ++i) {
                for (int j = 1; j < local_ny_-1; ++j) {
                    u_[i][j] = u_old_[i][j] + alpha_ * dt_ * (
                        (u_old_[i+1][j] - 2*u_old_[i][j] + u_old_[i-1][j]) / (dx_*dx_) +
                        (u_old_[i][j+1] - 2*u_old_[i][j] + u_old_[i][j-1]) / (dy_*dy_)
                    );
                }
            }
            
            // Échange des tableaux
            std::swap(u_, u_old_);
            
            if (step % 100 == 0 && rank_ == 0) {
                double global_error = compute_error();
                // Réduire l'erreur sur le processus 0
                double local_error = global_error;
                MPI_Reduce(&local_error, &global_error, 1, MPI_DOUBLE, MPI_SUM, 0, MPI_COMM_WORLD);
                if (rank_ == 0) {
                    std::cout << "Step " << step << ", Error: " << global_error 
                             << " (Processes: " << size_ << ")" << std::endl;
                }
            }
        }
    }

private:
    int rank_, size_;
    int local_nx_, local_ny_;
    
    void exchange_boundaries() {
        // À implémenter: échanger les bords avec MPI_Send/MPI_Recv
        // ou MPI_Sendrecv
    }
};

int main(int argc, char* argv[]) {
    MPI_Init(&argc, &argv);
    
    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    // Configuration globale
    int global_nx = 1024, global_ny = 1024;
    double alpha = 0.1;
    double dt = 0.001;
    double dx = 0.01, dy = 0.01;
    int nsteps = 100;
    
    // Décomposition de domaine (simple découpage en bandes)
    int local_nx = global_nx / size;
    int local_ny = global_ny;
    
    MPISolver solver(global_nx, global_ny, alpha, dt, dx, dy, 
                     rank, size, local_nx, local_ny);
    solver.initialize();
    
    double start = MPI_Wtime();
    solver.solve(nsteps);
    double end = MPI_Wtime();
    
    if (rank == 0) {
        std::cout << "Temps d'exécution MPI (" << size << " processus): " 
                  << (end - start) << "s" << std::endl;
    }
    
    MPI_Finalize();
    return 0;
}
