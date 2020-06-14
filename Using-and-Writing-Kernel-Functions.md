## Using Kernel Functions

Kernel functions used in H2Pack should be non-oscillatory, translationally-invariant, and symmetric. 

### Using Optimized Kernels in H2Pack

The performance of H2Pack relies on the performance of evaluating the kernel function. H2Pack provides the following optimized kernels (![](https://latex.codecogs.com/svg.latex?r%20=%20\|x%20-%20y\|), 2D / 3D means the point coordinate dimension):

* 2D Laplace: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20\log(r))
* 3D Coulomb: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20%20=%201%20/%20r)
* 2D & 3D Gaussian: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20\exp(-l%20r^2)), ![](https://latex.codecogs.com/svg.latex?l) is a scalar parameter
* 2D & 3D Matern 3/2: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20%20=%20(1%20+%20\sqrt{3}%20l%20%20r)%20\exp(-%20\sqrt{3}%20l%20%20r)), ![](https://latex.codecogs.com/svg.latex?l) is a scalar parameter
* 2D & 3D Quadratic: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20=%20(1%20+%20cr^2)^a), ![](https://latex.codecogs.com/svg.latex?c,%20r) are two scalar parameters
* 3D Stokes: ![](https://latex.codecogs.com/svg.latex?K(x,%20y)%20%20=%20\frac{1}{r}%20I%20+%20\frac{(x-y)(x-y)^T}{r^3})
* 3D RPY, each particle may have different radii, with a scalar parameter ![](https://latex.codecogs.com/svg.latex?\eta)

To use these optimized kernels, add `#include "H2Pack_kernels.h"` to your C/C++ file. 

* For `kernel_eval_fptr`, the optimized scalar kernels (i.e. except Stokes & RPY) are named as `<kernel_prefix>_eval_intrin_d`, the suffix `_intrin_d` means the function is manually vectorized for double precision. For 3D Stokes kernel, the function is `Stokes_eval_std`. For 3D RPY kernel, the function is `RPY_eval_std`. 
* For `kernel_bimv_fptr`, the optimized kernels are named as `<kernel_prefix>_krnl_bimv_intrin_d`, the suffix `_intrin_d` means the function is manually vectorized for double precision.
* For `krnl_bimv_flop`, the value are named as `<kernel_prefix>_krnl_bimv_flop`. 

Kernel naming prefixes: 

| Kernel             | Naming Prefix      |
| ------------------ | ------------------ |
| 2D Laplace         | Laplace_2D         |
| 3D Coulomb         | Coulomb_3D         |
| 2D & 3D Gaussian   | Gaussian\_{2, 3}D  |
| 2D & 3D Matern 3/2 | Matern32\_{2, 3}D  |
| 2D & 3D Quadratic  | Quadratic_\{2, 3}D |
| 3D Stokes          | Stokes             |
| 3D RPY             | RPY                |

An example code for using 3D Gaussian kernel:

```c
// Kernel configuration
DTYPE krnl_param[1] = {2.0}; 
kernel_eval_fptr krnl_eval = Gaussian_3D_eval_intrin_d;
kernel_bimv_fptr krnl_bimv = Gaussian_3D_krnl_bimv_intrin_d;
int krnl_bimv_flop = Gaussian_3D_krnl_bimv_flop;
// Constructing proxy points
H2P_dense_mat_t *pp;
DTYPE max_L = h2pack->enbox[h2pack->root_idx * 2 * pt_dim + pt_dim];
H2P_generate_proxy_point_ID(
    pt_dim, krnl_dim, rel_tol, h2pack->max_level, 
    h2pack->min_adm_level, max_L, krnl_param, krnl_eval, &pp
);
// Constructing H2 representation
int BD_JIT = 1;
H2P_build(
    h2pack, pp, BD_JIT, krnl_param, 
    krnl_eval, krnl_bimv, krnl_bimv_flop
);
```

### Writing Your Kernel

To use your new kernel in H2Pack, you need to write a Kernel Matrix Evaluation (KME) function. A KME function MUST use the following definition: 

```c
// Input parameters:
//   coord0     : Matrix, size pt_dim-by-ld0, coordinates of the 1st point set
//   ld0        : Leading dimension of coord0, should be >= n0
//   n0         : Number of points in coord0 (each column in coord0 is a coordinate)
//   coord1     : Matrix, size pt_dim-by-ld1, coordinates of the 2nd point set
//   ld1        : Leading dimension of coord1, should be >= n1
//   n1         : Number of points in coord1 (each column in coord0 is a coordinate)
//   ldm        : Leading dimension of the kernel matrix
//   krnl_param : Pointer to kernel function parameter array
// Output parameter:
//   mat : Obtained kernel matrix, size n0-by-ld1
void name_of_your_kernel(
    const DTYPE *coord0, const int ld0, const int n0,
    const DTYPE *coord1, const int ld1, const int n1,
    const void *krnl_param, DTYPE *mat, const int ldm
);
```

It looks a little scary, but don't be scared! Let me explain it to you. 

A KME function takes two sets of point coordinates and a parameter array as input and returns a kernel matrix. Two sets of point coordinates: `coord0` is a `pt_dim`-by-`ld0` row-major matrix, its first `n0` columns are point coordinates, and `n0` <= `ld0`. `coord1` is a `pt_dim`-by-`ld1` row-major matrix, its first `n1` columns are point coordinates, and `n1` <= `ld1`. The parameter array `krnl_param` contains the parameters used by the kernel. The returning matrix is a row-major matrix of size `n0`-by-`ld1`, its first `n0`-by-`n1` block stores the kernel matrix. 

An example of a 3D Gaussian kernel:

```c
void Gaussian_3D_eval_std(
    const DTYPE *coord0, const int ld0, const int n0,
    const DTYPE *coord1, const int ld1, const int n1,
    const void *krnl_param, DTYPE *mat, const int ldm
)
{
    const DTYPE *x0 = coord0 + ld0 * 0, *x1 = coord1 + ld1 * 0;
    const DTYPE *y0 = coord0 + ld0 * 1, *y1 = coord1 + ld1 * 1;
    const DTYPE *z0 = coord0 + ld0 * 2, *z1 = coord1 + ld1 * 2;
    const DTYPE *krnl_param_ = (DTYPE*) krnl_param;
    const DTYPE l = krnl_param_[0];
    for (int i = 0; i < n0; i++)
    {
        const DTYPE x0_i = x0[i], y0_i = y0[i], z0_i = z0[i];
        DTYPE *kmat_i = kmat + i * ldm;
        #pragma omp simd  // Don't forget it! 
        for (int j = 0; j < n1; j++)
        {
            DTYPE dx = x1[j] - x0_i;
            DTYPE dy = y1[j] - y0_i;
            DTYPE dz = z1[j] - z0_i;
            DTYPE r2 = dx * dx + dy * dy + dz * dz;
            kmat_i[j] = DEXP(-l * r2);
        }
    }
}
```

 ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction,![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec in JIT mode, and ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matmul in JIT mode all need to evaluate a large number of kernel matrix blocks.  We know that it would be easier for users to program a function evaluating the kernel function for just a single pair of points.  However, such a single-value kernel function is not efficient enough. A KME function has just a few more lines than a single-value function, but it allows the compiler to vectorize kernel evaluations and get better performance. That's why we need the line `#pragma omp simd`. 

You may also have noticed that we used a function `DEXP()` instead of `exp()`. `DEXP` is a macro defined in `src/include/H2Pack_config.h`, and by default `DEXP` is defined as `exp`. Use `DEXP()` instead of `exp()` allows H2Pack and your kernel to be [used in single precision mode](https://github.com/huanghua1994/H2Pack/wiki/Using-Single-Precision-Mode) without extra work. 

Note, you don't need to worry about (and you should not try) parallelizing your KME function with multiple threads. A KME function should be single-threaded and should only use variables or memory that can be updated by the current thread.

For better ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec performance, please read [Writing Bi-Kernel Matvec (BKM) Functions](https://github.com/huanghua1994/H2Pack/wiki/Writing-BKM-Functions). Don't worry, you can still use the JIT mode without providing a BKM function. 

For even better  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-construction, ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matvec in JIT mode, and  ![](https://latex.codecogs.com/svg.latex?\mathcal{H}^2)-matmul in JIT mode performance, please read [Using Vector Wrapper Functions in Kernel Functions](https://github.com/huanghua1994/H2Pack/wiki/Using-VWF-in-Kernel-Functions). 