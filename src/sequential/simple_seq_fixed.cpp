#include <iostream>
#include <vector>
#include <chrono>
#include <cmath>
#include <fstream>

class SimpleHeatSolver {
private:
    int nx, ny;
    double alpha, dt, dx, dy;
    std::vector<std::vector<double>> u, u_old;
    
public:
    SimpleHeatSolver(int nx, int ny, double alpha, double dt, double dx, double dy)
        : nx(nx), ny(ny), alpha(alpha), dt(dt), dx(dx), dy(dy) {
        u.resize(nx, std::vector<double>(ny, 0.0));
        u_old.resize(nx, std::vector<double>(ny, 0.0));
    }
    
    void initialize() {
        int center_x = nx / 2;
        int center_y = ny / 2;
        
        for (int i = 0; i < nx; ++i) {
            for (int j = 0; j < ny; ++j) {
                double dist = std::sqrt(std::pow(i - center_x, 2) + std::pow(j - center_y, 2));
                u[i][j] = std::exp(-dist * dist / 100.0);
                u_old[i][j] = u[i][j];
            }
        }
    }
    
    void solve(int nsteps) {
        for (int step = 0; step < nsteps; ++step) {
            // Conditions aux limites
            for (int i = 0; i < nx; ++i) {
                u_old[i][0] = u[i][0];
                u_old[i][ny-1] = u[i][ny-1];
            }
            
            for (int j = 0; j < ny; ++j) {
                u_old[0][j] = u[0][j];
                u_old[nx-1][j] = u[nx-1][j];
            }
            
            // Itération
            for (int i = 1; i < nx-1; ++i) {
                for (int j = 1; j < ny-1; ++j) {
                    u[i][j] = u_old[i][j] + alpha * dt * (
                        (u_old[i+1][j] - 2*u_old[i][j] + u_old[i-1][j]) / (dx*dx) +
                        (u_old[i][j+1] - 2*u_old[i][j] + u_old[i][j-1]) / (dy*dy)
                    );
                }
            }
            
            // Échange
            for (int i = 0; i < nx; ++i) {
                for (int j = 0; j < ny; ++j) {
                    std::swap(u[i][j], u_old[i][j]);
                }
            }
            
            if (step % 100 == 0) {
                std::cout << "Step " << step << std::endl;
            }
        }
    }
    
    void save(const std::string& filename) {
        std::ofstream file(filename);
        for (int i = 0; i < nx; ++i) {
            for (int j = 0; j < ny; ++j) {
                file << u[i][j] << " ";
            }
            file << "\n";
        }
        file.close();
    }
};

int main(int argc, char* argv[]) {
    std::cout << "Solveur séquentiel simple - Équation de la chaleur 2D" << std::endl;
    
    int nx = 256, ny = 256;
    if (argc > 1) {
        nx = std::atoi(argv[1]);
        ny = nx;
    }
    double alpha = 0.1, dt = 0.001, dx = 0.01, dy = 0.01;
    int nsteps = 500;
    
    std::cout << "Taille de la grille: " << nx << "x" << ny << std::endl;
    std::cout << "Nombre d'itérations: " << nsteps << std::endl;
    std::cout << "Alpha: " << alpha << ", dt: " << dt << std::endl;
    
    SimpleHeatSolver solver(nx, ny, alpha, dt, dx, dy);
    solver.initialize();
    
    auto start = std::chrono::high_resolution_clock::now();
    solver.solve(nsteps);
    auto end = std::chrono::high_resolution_clock::now();
    
    std::chrono::duration<double> elapsed = end - start;
    std::cout << "Temps d'exécution: " << elapsed.count() << " secondes" << std::endl;
    
    solver.save("data/output/solution_sequential.dat");
    std::cout << "Solution sauvegardée dans data/output/solution_sequential.dat" << std::endl;
    
    return 0;
}
