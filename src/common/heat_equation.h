// En-tête commun pour l'équation de la chaleur
#ifndef HEAT_EQUATION_H
#define HEAT_EQUATION_H

#include <vector>
#include <string>
#include <chrono>
#include <cmath>
#include <fstream>  // Ajouté pour std::ofstream
#include <iostream> // Ajouté pour std::cout

class HeatSolver {
public:
    // Constructeur
    HeatSolver(int nx, int ny, double alpha, double dt, double dx, double dy) 
        : nx_(nx), ny_(ny), alpha_(alpha), dt_(dt), dx_(dx), dy_(dy) {
        u_.resize(nx_, std::vector<double>(ny_, 0.0));
        u_old_.resize(nx_, std::vector<double>(ny_, 0.0));
    }
    
    // Initialisation
    virtual void initialize() {
        // Condition initiale: pic de chaleur au centre
        int center_x = nx_ / 2;
        int center_y = ny_ / 2;
        for (int i = 0; i < nx_; ++i) {
            for (int j = 0; j < ny_; ++j) {
                double dist = std::sqrt(std::pow(i - center_x, 2) + std::pow(j - center_y, 2));
                u_[i][j] = std::exp(-dist * dist / 100.0);
                u_old_[i][j] = u_[i][j];
            }
        }
    }
    
    // Méthode virtuelle pure
    virtual void solve(int nsteps) = 0;
    
    // Calcul d'erreur
    virtual double compute_error() const {
        double error = 0.0;
        // Calcul simple de l'erreur (norme L2)
        for (int i = 1; i < nx_-1; ++i) {
            for (int j = 1; j < ny_-1; ++j) {
                double diff = u_[i][j] - u_old_[i][j];
                error += diff * diff;
            }
        }
        return std::sqrt(error);
    }
    
    // Sauvegarde
    virtual void save_solution(const std::string& filename) const {
        std::ofstream file(filename);
        if (file.is_open()) {
            for (int i = 0; i < nx_; ++i) {
                for (int j = 0; j < ny_; ++j) {
                    file << u_[i][j] << " ";
                }
                file << "\n";
            }
            file.close();
        }
    }
    
    // Getters
    int get_nx() const { return nx_; }
    int get_ny() const { return ny_; }
    
protected:
    int nx_, ny_;
    double alpha_, dt_, dx_, dy_;
    std::vector<std::vector<double>> u_;  // Solution actuelle
    std::vector<std::vector<double>> u_old_;  // Solution précédente
};

#endif
