#include <iostream>
#include <vector>
#include <chrono>
#include <cmath>
#include <fstream>
#include <omp.h>

class SimpleOpenMPHeatSolver {
private:
    int nx, ny;
    double alpha, dt, dx, dy;
    std::vector<std::vector<double>> u, u_new;
    
public:
    SimpleOpenMPHeatSolver(int nx, int ny, double alpha, double dt, double dx, double dy)
        : nx(nx), ny(ny), alpha(alpha), dt(dt), dx(dx), dy(dy) {
        u.resize(nx, std::vector<double>(ny, 0.0));
        u_new.resize(nx, std::vector<double>(ny, 0.0));
    }
    
    void initialize() {
        int center_x = nx / 2;
        int center_y = ny / 2;
        
        #pragma omp parallel for collapse(2)
        for (int i = 0; i < nx; ++i) {
            for (int j = 0; j < ny; ++j) {
                double dist = std::sqrt(std::pow(i - center_x, 2) + std::pow(j - center_y, 2));
                u[i][j] = std::exp(-dist * dist / 100.0);
            }
        }
    }
    
    void solve(int nsteps) {
        double time_start = omp_get_wtime();
        
        // Une seule région parallèle pour tout le calcul
        #pragma omp parallel
        {
            for (int step = 0; step < nsteps; ++step) {
                // Conditions aux limites - copie des bords
                #pragma omp for nowait
                for (int i = 0; i < nx; ++i) {
                    u_new[i][0] = u[i][0];
                    u_new[i][ny-1] = u[i][ny-1];
                }
                
                #pragma omp for nowait
                for (int j = 0; j < ny; ++j) {
                    u_new[0][j] = u[0][j];
                    u_new[nx-1][j] = u[nx-1][j];
                }
                
                // Barrière pour s'assurer que les bords sont copiés
                #pragma omp barrier
                
                // Itération parallèle principale
                #pragma omp for collapse(2) schedule(static)
                for (int i = 1; i < nx-1; ++i) {
                    for (int j = 1; j < ny-1; ++j) {
                        u_new[i][j] = u[i][j] + alpha * dt * (
                            (u[i+1][j] - 2*u[i][j] + u[i-1][j]) / (dx*dx) +
                            (u[i][j+1] - 2*u[i][j] + u[i][j-1]) / (dy*dy)
                        );
                    }
                }
                
                // Échange des pointeurs (plus efficace que copier)
                #pragma omp single
                {
                    u.swap(u_new);
                }
                
                // Affichage périodique
                if (step % 100 == 0) {
                    #pragma omp master
                    {
                        double time_now = omp_get_wtime();
                        std::cout << "Step " << step 
                                  << " (Threads: " << omp_get_num_threads() 
                                  << ", Time: " << (time_now - time_start) << "s)" 
                                  << std::endl;
                    }
                }
                
                // Barrière implicite à la fin de l'itération
            }
        }
    }
    
    void save(const std::string& filename) {
        std::ofstream file(filename);
        #pragma omp parallel for
        for (int i = 0; i < nx; ++i) {
            std::string line;
            for (int j = 0; j < ny; ++j) {
                line += std::to_string(u[i][j]) + " ";
            }
            #pragma omp critical
            file << line << "\n";
        }
        file.close();
    }
};

int main(int argc, char* argv[]) {
    // Déterminer le nombre de threads
    int num_threads = 1;
    if (argc > 1) num_threads = std::atoi(argv[1]);
    
    // Taille de la grille (modifiable via ligne de commande)
    int nx = 512, ny = 512;
    if (argc > 2) {
        nx = std::atoi(argv[2]);
        ny = nx;
    }
    
    // Paramètres physiques
    double alpha = 0.1, dt = 0.001, dx = 0.01, dy = 0.01;
    int nsteps = 500;
    
    // Configuration OpenMP
    omp_set_num_threads(num_threads);
    omp_set_dynamic(0);
    
    // Affichage des informations
    std::cout << "==========================================" << std::endl;
    std::cout << "Solveur OpenMP optimisé - Équation de la chaleur 2D" << std::endl;
    std::cout << "==========================================" << std::endl;
    std::cout << "Nombre de threads: " << num_threads << std::endl;
    std::cout << "Taille de la grille: " << nx << "x" << ny << std::endl;
    std::cout << "Nombre d'itérations: " << nsteps << std::endl;
    std::cout << "Alpha: " << alpha << ", dt: " << dt << std::endl;
    std::cout << "Compilé avec OpenMP: " << _OPENMP << std::endl;
    std::cout << "------------------------------------------" << std::endl;
    
    SimpleOpenMPHeatSolver solver(nx, ny, alpha, dt, dx, dy);
    solver.initialize();
    
    double start = omp_get_wtime();
    solver.solve(nsteps);
    double end = omp_get_wtime();
    
    std::cout << "------------------------------------------" << std::endl;
    std::cout << "Temps d'exécution total: " << (end - start) << " secondes" << std::endl;
    std::cout << "Performance: " << (nx * ny * nsteps / (end - start) / 1e6) << " Mpoints/s" << std::endl;
    
    solver.save("data/output/solution_openmp_optimized.dat");
    std::cout << "Solution sauvegardée dans data/output/solution_openmp_optimized.dat" << std::endl;
    
    return 0;
}
