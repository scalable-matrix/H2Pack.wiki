Constructing an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) representation involves the low-rank approximation of many kernel blocks of the form _K(X<sub>0</sub>,Y<sub>0</sub>)_, where _X<sub>0</sub>_ is inside a box and _Y<sub>0</sub>_ is well separated from the box.
The proxy point method efficiently compresses such _K(X<sub>0</sub>,Y<sub>0</sub>)_ via compressing a small intermediate block _K(X<sub>0</sub>,Y<sub>p</sub>)_ defined by artificial _proxy points_ _Y<sub>p</sub>_. 

There are two schemes provided for selecting these proxy points:

* **Numerical proxy points**: _Y<sub>p</sub>_ is selected numerically from a large number of points in the domain that is well-separated from _X<sub>0</sub>_. This selection works for any given kernel but requires relatively expensive computation. 

* **Proxy surface points**: _Y<sub>p</sub>_ lies uniformly on a proxy surface that separates _X<sub>0</sub>_ and _Y<sub>0</sub>_. This selection works for kernels from potential theory where Green's theorem holds. Experimentally, for a relative error threshold 10<sup>-k</sup>, selecting _k_ (or _k<sup>2</sup>_) uniform grid points on each face of the proxy surface in 2D (or 3D) are sufficient.

Please see the reference papers on the [main page](https://github.com/scalable-matrix/H2Pack.wiki/README.md) for some examples of proxy points.

## Reuse of numerical proxy points

A set of numerical proxy points depends on three factors: kernel function, relative error threshold, and the box where _X<sub>0</sub>_ lies. 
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
