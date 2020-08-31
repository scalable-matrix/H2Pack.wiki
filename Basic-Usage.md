## Outline of H2Pack
### Input
To construct and apply an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation of a kernel matrix ![](https://latex.codecogs.com/svg.latex?K(X,X)), the following inputs are needed: 

* Point set ![](https://latex.codecogs.com/svg.latex?X)
  * `pt_dim`: dimension of the space where the points are (presently only support 1D, 2D, and 3D)
  * `n_point`: number of the points 
  * `coord`: coordinates of the points, of dimension `pt_dim * n_point`
* Kernel function ![](https://latex.codecogs.com/svg.latex?K(x,y))
  * `krnl_eval`: a function handler that takes two sets of points ![](https://latex.codecogs.com/svg.latex?X_0,%20Y_0) and outputs kernel block ![](https://latex.codecogs.com/svg.latex?K(X_0,Y_0))
  * `krnl_param`: possible parameters for the kernel function
  * `krnl_dim`: the dimension of kernel function, e.g., scalar kernel like Gaussian has `krnl_dim = 1` and tensor kernels like Stokes has `krnl_dim = 3`
  
  **Note:** Please see [Using and Writing Kernel Functions](https://github.com/huanghua1994/H2Pack/wiki/Using-and-Writing-Kernel-Functions) for how to apply and define `krnl_param` and `krnl_eval`. 
* Parameter for the low-rank approximation in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction 
  * `rel_tol` with compression mode `QR_REL_NRM`: a relative error threshold for involved low-rank approximation
  * `abs_tol` with compression mode `QR_ABS_NRM`: an absolute error threshold for involved low-rank approximation
  * `rank` with compression mode `QR_RANK`: a fixed rank for involved low-rank approximation
  
  **Note:** `rel_tol` with `QR_REL_NRM` is usually preferred and could provide ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-vector multiplication with relative error around ![](https://latex.codecogs.com/svg.latex?O)(`rel_tol`)

### Basic Framework
The typical usage of H2Pack involves the following ordered steps: 
1. Initialize an H2Pack data structure
<br/>  **Involved function:** `H2P_init()`
  
2. Hierarchically partition the point set `coord`, which bisects each dimension and is associated with a 2-/4-/8-ary partition tree for 1D/2D/3D points
<br/>  **Involved function:** `H2P_partition_points()`  

3. Construct the proxy points that are used for low-rank interpolative decomposition (ID) in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction.
    <br/>  **Involved function:** `H2P_generate_proxy_point_surface()` and `H2P_generate_proxy_point_ID_file()`
    <br/>  **Remarks:** The proxy points are used for efficiently compressing matrix blocks in ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction. H2Pack provides two proxy point selection schemes. 

   * `H2P_generate_proxy_point_surface()` only works for kernels from potential theory such as 2D/3D Laplace kernels and takes negligible precomputation cost. 
   * `H2P_generate_proxy_point_ID_file()` works for general kernels but takes expensive precomputation cost  

4. Construct an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation
    <br/>  **Involved function:** `H2P_build()`
    <br/>  **Remarks:** In an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation, there are many kernel blocks that can be either precomputed and stored or dynamically computed when needed. This corresponds to two different modes in H2Pack: ahead-of-time (AOT) mode or just-in-time (JIT) mode

   * In AOT mode, H2Pack computes and stores all these kernel blocks during ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction. 
   * In JIT mode, H2Pack computes these blocks dynamically during ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-vector and matrix-matrix multiplications.  

   For performance difference between the two modes, see [Two Running Modes for H2Pack](https://github.com/huanghua1994/H2Pack/wiki/Two-Running-Modes-for-H2Pack))

5. Multiply the ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation by matrices or vectors 
<br/>  **Involved function:** `H2P_matmul()` and `H2P_matvec()`

6. Destroy the H2Pack data structure
<br/>  **Involved function:** `H2P_destroy()`



## Detailed usage of H2Pack 

### Step 0: Add H2Pack header file and Compiling

To use H2Pack in a C/C++ file, you need add  `#include "H2Pack.h"` in the C/C++ file and add  `-I<H2Pack path>/src/include` to the compiling flag. You can also add `#include "H2Pack_kernels.h"` to use some optimized kernels H2Pack provides (please read  [Using and Writing Kernel Functions](https://github.com/huanghua1994/H2Pack/wiki/Using-and-Writing-Kernel-Functions)  for more information).

### Step 1: Initialize an H2Pack data structure

Define a pointer to a H2Pack data structure and call `H2P_init()` to initialize a H2Pack data structure. For example, use the following code to initialize a H2Pack data structure for a scalar kernel function (the output of ![](https://latex.codecogs.com/svg.latex?K(x,%20y)) is a scalar) for 3D points and set the relative error threshold to be ![](https://latex.codecogs.com/svg.latex?10^{-6}). 

```c
int pt_dim = 3, krnl_dim = 1;
DTYPE rel_tol = 1e-6;
kernel_eval_fptr krnl_eval = Coulomb_3D;
void *krnl_param = NULL
H2Pack_p h2pack;
H2P_init(&h2pack, pt_dim, krnl_dim, QR_REL_NRM, &rel_tol);
```

**Note:**`DTYPE` is a macro defined in `src/include/H2Pack_config.h`. `DTYPE` controls the floating point data type used in H2Pack, and by default is defined as `double`. 

The definition of `H2P_init()` is:

```c
// Input parameters:
//   pt_dim        : Dimension of point coordinate
//   krnl_dim      : Dimension of kernel function output
//   QR_stop_type  : Partial QR stop criteria: QR_RANK, QR_REL_NRM, or QR_ABS_NRM
//   QR_stop_param : Pointer to QR stop parameter
// Output parameter:
//   h2pack_ : Initialized H2Pack data structure
void H2P_init(
    H2Pack_p *h2pack_, const int pt_dim, const int krnl_dim, 
    const int QR_stop_type, void *QR_stop_param
);
```

### Step 2: Hierarchically partition the point set

Call `H2P_partition_points()` to perform the hierarchical partitioning for your points. The definition of `H2P_partition_points()` is:

```c
// Input parameters:
//   n_point         : Number of points
//   coord           : Size pt_dim * n_point, each column is the coordinate of a point
//   max_leaf_points : Maximum point in a leaf node's box. If <= 0, will use 200 for
//                     2D points and 400 for 3D
//   max_leaf_size   : Maximum edge length of a leaf node's box. If == 0, max_leaf_points
//                     will be the only restriction.
//   h2pack          : H2Pack data structure initialized using H2P_init()
// Output parameter:
//   h2pack : H2Pack structure with point partitioning info
void H2P_partition_points(
    H2Pack_p h2pack, const int n_point, const DTYPE *coord, 
    int max_leaf_points, DTYPE max_leaf_size
);
```
Usually, you can use `max_leaf_points = 0` and `max_leaf_size = 0` for `H2P_partition_points()`. If you need to use the numerical proxy point selection scheme (the first method in Step 3), you should call `H2P_calc_enclosing_box()` before calling `H2P_partition_points()`. The definition of `H2P_calc_enclosing_box()` is:

```c
// Input parameters:
//   pt_dim  : Point dimension
//   n_point : Number of points
//   coord   : Size pt_dim-by-npt, each column is the coordinate of a point
//   fname   : Proxy point file name, can be NULL
// Output parameter:
//   enbox_ : Box that encloses all points in this node.
//            enbox[0 : pt_dim-1] are the corner with the smallest
//            x/y/z/... coordinates. enbox[pt_dim : 2*pt_dim-1] are 
//            the sizes of this box.
void H2P_calc_enclosing_box(const int pt_dim, const int n_point, const DTYPE *coord, const char *fname, DTYPE **enbox_);
```

`H2P_calc_enclosing_box` calculates the enclosing box of a given set of points and adjust it if the proxy point file is provided so you can reuse the proxy points in the proxy point file later. Here is an example code:

```c
// The next two lines use the default values in H2Pack for maximum number
// of points in the leaf node and maximum edge length of leaf box. You can 
// change these values. 
int max_leaf_points = 0;
DTYPE max_leaf_size = 0.0;
char *pp_fname = "./PP_3DCoulomb_1e-6.dat";
// The last paramate of H2P_calc_enclosing_box MUST BE &h2pack->root_enbox 
// for reusing proxy points in the file
H2P_calc_enclosing_box(pt_dim, n_point, coord, pp_fname, &h2pack->root_enbox);
H2P_partition_points(h2pack, n_point, coord, max_leaf_points, max_leaf_size);
```



<!--A special case is using the RPY kernel. We need to ensure the size of each leaf box >= 2 * max(radii), so use the following code *before* calling `H2P_partition_points()`: 

```c
DTYPE max_leaf_size = 0.0;
int max_leaf_points = 0;    // You can change this value
H2P_run_RPY(h2pack);        // Enable special internal settings for RPY kernel
DTYPE *radii = coord + pt_dim * n_point; 
for (int i = 0; i < n_point; i++)
    max_leaf_size = (max_leaf_size < radii[i]) ? radii[i] : max_leaf_size;
max_leaf_size *= 4.0;
H2P_partition_points(h2pack, n_point, coord, max_leaf_points, max_leaf_size);
```
Here `coord` is a (pt_dim+1)-by-n_point matrix instead of a pt_dim-by-n_point matrix. The last row of `coord` contains particle radii. 
NOTE_XIN: let's consider a specific section for PRY kernel after our paper is published or uploaded to Arxiv'
-->



**Note:** After the hierarchical partitioning, a set of preordered point coordinates is stored in `h2pack->coord` for performance.
Array `h2pack->coord_idx` stores the mappings from `h2pack->coord` to the input point set `coord`: the i-th point in `h2pack->coord` is the `h2pack->coord_idx[i]`-th point in `coord`.
When doing ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-vector and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-matrix multiplications, the input and output vectors/matrices are automatically reordered accordingly using `h2pack->coord_idx`. External programs do not need to worry about reordering. 


### Step 3: Select proxy points for ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction

H2Pack provides two methods to select proxy points for ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction

**The first method** is a numerical selection scheme that works for general kernel function. An example code:

```c
// For storing proxy points on each level
H2P_dense_mat_p *pp;
char *pp_fname = "./PP_3DCoulomb_1e-6.dat";  // You can choose any file name you like
H2P_generate_proxy_point_ID_file(h2pack, krnl_param, krnl_eval, pp_fname, &pp);
```

The definition of `H2P_generate_proxy_point_ID_file()` is:

```c
// Input parameters:
//   h2pack     : Initialized H2Pack structure
//   krnl_param : Pointer to kernel function parameter array
//   krnl_eval  : Pointer to kernel matrix evaluation function
//   fname      : Proxy point file name, if == NULL or cannot find that file, compute all proxy points
// Output parameter:
//   pp_  : Array of proxy points for each level
void H2P_generate_proxy_point_ID_file(
    H2Pack_p h2pack, const void *krnl_param, kernel_eval_fptr krnl_eval, 
    const char *fname, H2P_dense_mat_p **pp_
);
```

This function will try to load the proxy points from a file and reuse as much proxy points as possible. After all proxy points are generated, it will update the same file with newly generated proxy points. If `krnl_dim` or `krnl_eval` changes, you should call this function again to generate a new set of proxy points. Using the old proxy points could lead to inaccurate ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction. For the same kernel ( `krnl_dim` and `krnl_eval` remain unchanged), it is also suggested that you use different sets of proxy points for different relative accuracy to achieve best performance. 

**The second method** is to select proxy surface points which work for kernel functions from potential theory. such as 2D/3D Laplace kernel, 3D Stokes kernel, and 3D RPY kernel. An example code:

```c
// For storing proxy points on each level
H2P_dense_mat_p *pp;    
// The edge length of the root box enclosing all the points
DTYPE max_L = h2pack->root_enbox[pt_dim];
// Parameters used to decide the number of proxy surface points
// This is a heuristic method that works based on numerical tests
int num_pp, num_pp_dim = ceil(-log10(rel_tol));
if (num_pp_dim < 4 ) num_pp_dim = 4;
if (num_pp_dim > 10) num_pp_dim = 10;
if (pt_dim == 2) num_pp = 2 * pt_dim * num_pp_dim;
if (pt_dim == 3) num_pp = 2 * pt_dim * num_pp_dim * num_pp_dim;
H2P_generate_proxy_point_surface(
    pt_dim, pt_dim, num_pp, h2pack->max_level, 
    h2pack->min_adm_level, max_L, &pp
);
```

The definition of `H2P_generate_proxy_point_surface()` is:

```c
// Input parameters:
//   pt_dim      : Dimension of point coordinate
//   xpt_dim     : Dimension of extended point coordinate 
//                 (for points with radius info xpt_dim == pt_dim+1, otherwise xpt_dim == pt_dim)
//   min_npts    : Minimum number of proxy points on the box surface
//   max_level   : Maximum level (included) of a H2 tree, (root level == 0)
//   start_level : Minimum level that needs proxy points
//   max_L       : The size of the root node's enclosing box
// Output parameter:
//   pp_  : Array of proxy points for each level
void H2P_generate_proxy_point_surface(
    const int pt_dim, const int xpt_dim, const int min_npts, const int max_level, 
    const int start_level, DTYPE max_L, H2P_dense_mat_p **pp_
);
```

If any of `tol_norm` and `max_L` changes, you should call `H2P_generate_proxy_point_surface()` to generate a new set of proxy points. Using the old proxy points could lead to inaccurate  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix construction. 

**Note:** To destroy a set of proxy points, use the following code:

```c
for (int i = 0; i <= h2pack->max_level; i++)
    H2P_dense_mat_destroy(&pp[i]);
```

### Step 4: Construct an ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation

Call `H2P_build()` to construct the  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation. The definition of `H2P_build()` is:

```c
// Input parameters:
//   h2pack          : H2Pack structure with point partitioning info
//   pp              : Array of proxy points for each level
//   BD_JIT          : 0 or 1, if B and D matrices are computed just-in-time in matvec
//   krnl_param      : Pointer to kernel function parameter array
//   krnl_eval       : Pointer to kernel matrix evaluation function
//   krnl_bimv       : Pointer to kernel matrix bi-matvec function
//   krnl_bimv_flops : FLOPs needed in kernel bi-matvec
// Output parameter:
//   h2pack : H2Pack structure with H2 representation matrices
void H2P_build(
    H2Pack_p h2pack, H2P_dense_mat_p *pp, const int BD_JIT, void *krnl_param, 
    kernel_eval_fptr krnl_eval, kernel_bimv_fptr krnl_bimv, const int krnl_bimv_flops
);
```

`BD_JIT` controls if H2Pack is running in ahead-of-time (AOT) mode or just-in-time (JIT) mode.
If `BD_JIT = 0`, H2Pack computes and stores all kernel block components in the ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation. If `BD_JIT = 1`, H2Pack skips the computation of these blocks and compute them dynamically when needed in the multiplication. 

If your proxy points are generated by `H2P_generate_proxy_point_ID()`, you should use the same `krnl_param` and `krnl_eval` for `H2P_build`. `krnl_bimv` could be set as `NULL` if you don't know what/how to use and `krnl_bimv_flops` is only used for generating statistic information (for more information, please read [Bi-Kernel Matvec (BKM) Functions](https://github.com/huanghua1994/H2Pack/wiki/Bi-Kernel-Matvec-Functions)). 

### Step 5: Multiply the ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation by vectors and matrices

**Note:** Please double check whether you need to properly reorder the input and output vectors/matrices of ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-vector and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix-matrix multiplications using `h2pack->coord_idx`.

Call `H2P_matvec()` to multiply the constructed  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation by a vector. The definition of `H2P_matvec()` is:

```c
// Input parameters:
//   h2pack : H2Pack structure with H2 representation
//   x      : Size h2pack->krnl_mat_size, input dense vector
// Output parameter:
//   y      : Size h2pack->krnl_mat_size, output dense vector
void H2P_matvec(H2Pack_p h2pack, const DTYPE *x, DTYPE *y);
```

To multiply the constructed  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2) matrix representation by multiple vectors (a dense matrix), you can call `H2P_matvec` multiple times (if these vectors are stored in column-major format) or call `H2P_matmul()`. 
The definition of `H2P_matmul()` is:

```c
// Input parameters:
//   h2pack : H2Pack structure with H2 representation
//   layout : CblasRowMajor/CblasColMajor if x & y are stored in row/column-major style
//   n_vec  : Number of column vectors in mat_x
//   mat_x  : Size >= h2pack->krnl_mat_size * ldx, input dense matrix, the leading 
//            h2pack->krnl_mat_size-by-n_vec part of mat_x will be used
//   ldx    : Leading dimension of mat_x, should >= n_vec if layout == CblasRowMajor,
//            should >= h2pack->krnl_mat_size if layout == CblasColMajor
//   ldy    : Leading dimension of mat_y, the same requirement of ldx
// Output parameter:
//   mat_y  : Size is the same as mat_x, output dense matrix, mat_y := A_{H2} * mat_x
void H2P_matmul(
    H2Pack_p h2pack, const CBLAS_LAYOUT layout, const int n_vec, 
    const DTYPE *mat_x, const int ldx, DTYPE *mat_y, const int ldy
);
```

For performance comparison between calling multiple `H2P_matvec` and calling a single `H2P_matmul`, please read [Comparative tests on H2-matvec and H2-matmul](https://github.com/huanghua1994/H2Pack/wiki/Comparative-Tests-on-H2-matvec-and-H2-matmul).

### Step 6: Destroy an H2Pack data structure

Call `H2Pack_destroy(h2pack)` to destroy the H2Pack data structure pointed by `h2pack`. Before destroying it, you can call `H2P_print_statistic(h2pack)` to print statistic information of the H2Pack structure pointed by `h2pack`. Here is the example code:

```c
for (int i = 2; i <= h2pack->max_level; i++)
    H2P_dense_mat_destroy(&pp[i]);
H2P_destroy(&h2pack);  // Call it after destroying all proxy points
```



## Examples 

TODO: update example file names and descriptions