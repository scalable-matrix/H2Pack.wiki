Constructing an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) representation involves the low-rank approximation of many kernel blocks of form ![](https://latex.codecogs.com/svg.latex?K(X_0,Y_0)) where ![](https://latex.codecogs.com/svg.latex?X_0) is inside a box and ![](https://latex.codecogs.com/svg.latex?Y_0) is well separated from the box.
The proxy point method efficiently compresses such ![](https://latex.codecogs.com/svg.latex?K(X_0,Y_0)) via compressing a small intermediate block ![](https://latex.codecogs.com/svg.latex?K(X_0,Y_p)) defined by artificial _proxy points_ ![](https://latex.codecogs.com/svg.latex?Y_p). 

There are two schemes provided for selecting these proxy points:

* **Numerical proxy points**: ![](https://latex.codecogs.com/svg.latex?Y_p) is selected numerically from a large number of points in the domain well-separated from ![](https://latex.codecogs.com/svg.latex?X_0). This selection works for any given kernel but requires relatively expensive computation. 

* **Proxy surface points**: ![](https://latex.codecogs.com/svg.latex?Y_p) lies uniformly on a proxy surface that separates ![](https://latex.codecogs.com/svg.latex?X_0) and ![](https://latex.codecogs.com/svg.latex?Y_0). This selection works for kernels from potential theory where Green's theorem holds. Experimentally, for a relative error threshold ![](https://latex.codecogs.com/svg.latex?10^{-k}), selecting ![](https://latex.codecogs.com/svg.latex?k/k\times%20k) uniform grid points on each face of the proxy surface in 2D/3D are sufficient.

Please see the reference papers in the main page for some examples of proxy points.

## Reuse of numerical proxy points

A set of numerical proxy points depends on three factors: kernel function, relative error threshold, and the box where ![](https://latex.codecogs.com/svg.latex?X_0) lies. 
![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) construction uses several sets of proxy points for different-sized boxes.
If ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) representations are repeatedly constructed for different point sets but with fixed kernel and relative error threshold, the numerical proxy points can be precomputed and stored for reuse, which helps reduce the precomputation cost.

By providing a file name to store the proxy points, reusing these numerical proxy points is as follows


```c
//  if the file name is NULL, numerical proxy points are dynamically computed and discarded after use
char *pp_fname = "./PP_Coulomb3D_1e-6.dat"; 
//  the enclosing root box is properly adjusted to fit the box sizes that the proxy points in pp_fname can fit
H2P_calc_enclosing_box(pt_dim, n_point, coord, pp_fname, &h2pack->root_enbox);
H2P_partition_points(h2pack, n_point, coord, max_leaf_points, max_leaf_size);

//  Two scenarios: 
//  1. if pp_fname contains the needed proxy points, directly read the proxy points
//  2. otherwise, compute these proxy points and write to pp_fname for later reuse
H2P_dense_mat_p *pp;
H2P_generate_proxy_point_ID_file(h2pack, krnl_param, krnl_eval, pp_fname, &pp);
```

In the first run, it takes some time to generate several sets of proxy points for different-sized boxes and write them into the file, e.g., `./PP_Coulomb3D_1e-6.dat`. 
Using the same file path, the proxy points inside can then be reused. When the proxy points for a given box size cannot be found in the file, they will be numerically computed and also written into the file.

**Note:** Reusing proxy points for different kernel functions or different relative error thresholds can lead to inaccurate and inefficient ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) construction.