#include <iostream>
#include <vector>
#include <chrono>
#include <cmath>
#include <fstream>
#include <omp.h>

int main(int argc, char* argv[]) {
    int num_threads = 4;
    if (argc > 1) num_threads = std::atoi(argv[1]);
    
    int nx = 512, ny = 512;
    if (argc > 2) nx = ny = std::atoi(argv[2]);
    
    double alpha = 0.1, dt = 0.001, dx = 0.01, dy = 0.01;
    int nsteps = 500;
    
    omp_set_num_threads(num_threads);
    omp_set_dynamic(0);
    
    std::vector<std::vector<double>> u(nx, std::vector<double>(ny, 0.0));
    std::vector<std::vector<double>> unew(nx, std::vector<double>(ny, 0.0));
    
    // Initialisation
    int center_x = nx/2, center_y = ny/2;
    #pragma omp parallel for collapse(2)
    for (int i = 0; i < nx; ++i) {
        for (int j = 0; j < ny; ++j) {
            double dist = sqrt(pow(i-center_x,2) + pow(j-center_y,2));
            u[i][j] = exp(-dist*dist/100.0);
        }
    }
    
    double start = omp_get_wtime();
    
    // SIMPLE - une seule boucle parallèle par itération
    for (int step = 0; step < nsteps; ++step) {
        #pragma omp parallel for collapse(2)
        for (int i = 1; i < nx-1; ++i) {
            for (int j = 1; j < ny-1; ++j) {
                unew[i][j] = u[i][j] + alpha * dt * (
                    (u[i+1][j] - 2*u[i][j] + u[i-1][j]) / (dx*dx) +
                    (u[i][j+1] - 2*u[i][j] + u[i][j-1]) / (dy*dy)
                );
            }
        }
        
        // Copier les bords
        #pragma omp parallel for
        for (int i = 0; i < nx; ++i) {
            unew[i][0] = u[i][0];
            unew[i][ny-1] = u[i][ny-1];
        }
        
        #pragma omp parallel for
        for (int j = 0; j < ny; ++j) {
            unew[0][j] = u[0][j];
            unew[nx-1][j] = u[nx-1][j];
        }
        
        // Échange
        u.swap(unew);
    }
    
    double end = omp_get_wtime();
    
    std::cout << "Threads: " << num_threads << std::endl;
    std::cout << "Taille: " << nx << "x" << ny << std::endl;
    std::cout << "Temps: " << (end-start) << "s" << std::endl;
    std::cout << "Performance: " << (nx * ny * nsteps / (end-start) / 1e6) << " Mpoints/s" << std::endl;
    
    return 0;
}
