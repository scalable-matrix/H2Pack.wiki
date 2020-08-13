HSS provides experimental functions for HSS-related operation for kernel matrices. 

## Basic Framework
The typical usage of these HSS-related functions are quite similar to that of ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-related functions in [Using H2Pack](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack)

1. Initialize an H2Pack data structure and specify the HSS mode
<br/>  **Involved function:** `H2P_init()` and `H2P_run_HSS()`
  
2. Hierarchically partition the point set `coord`, which bisects each dimension and is associated with a 2-/4-/8-ary partition tree for 1D/2D/3D points
<br/>  **Involved function:** `H2P_partition_points()`  

3. Construct the proxy points that are used for low-rank interpolative decomposition (ID) in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction.
<br/>  **Involved function:** `H2P_generate_proxy_point_surface()` and `H2P_generate_proxy_point_ID()`
<br/>  **Remarks:** These are the same set of proxy points for ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction

4. Construct an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation
<br/>  **Involved function:** `H2P_build()`

5. Multiply the ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation by vectors and vectors
<br/>  **Involved function:** `H2P_matmul()` and `H2P_matvec()`

6. Construct the ULV decomposition of the HSS matrix representation by vectors and vectors
<br/>  **Involved function:** `H2P_HSS_ULV_Cholesky_factorize()` and `H2P_HSS_ULV_LU_factorize()`

7. Apply the ULV decomposition for direct solve of the HSS matrix representation
<br/>  **Involved function:** `H2P_HSS_ULV_Cholesky_solve()` and `H2P_HSS_ULV_LU_solve()`

6. Destroy the H2Pack data structure
<br/>  **Involved function:** `H2Pack_destroy()`


