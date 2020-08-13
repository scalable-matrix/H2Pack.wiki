**Goal:** demonstrate the H2 matrix-vector multiplication accuracy for different kernel functions and different relative error thresholds.

**Idea:** test on different kernels and different relative error thresholds, and list the H2 matrix-vector multiplication errors. 

## Test setting 
Test settings
* two 320000-point sets in 3D: ball point set and sphere point set (unit radius without scaling)
* two 320000-point sets in 2D: ball point set and sphere point set (unit radius without scaling)
* three different error threshold: 1e-3, 1e-6, 1e-9

Kernels:
* Gaussian kernel with different l 
* Matern kernel with different l 
* Multiquadric kernel with different c and a
* 2D/3D Coulomb kernel (proxy surface method)
* 3D Stokes kernel (proxy surface method)

## 2D Tests

## 3D Tests

