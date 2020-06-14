## Using Vector Wrapper Functions in Kernel Functions

In the example KME function in [Using and Writing Kernel Functions](https://github.com/huanghua1994/H2Pack/wiki/Using-and-Writing-Kernel-Functions) and BKM function in [Writing Bi-Kernel Matvec (BKM) Functions](https://github.com/huanghua1994/H2Pack/wiki/Writing-BKM-Functions), we used a compiler pragma `#pragma omp simd` to require the innermost loop to be automatically vectorized by compiler. Not all compilers can automatically vectorize a loop efficiently. Experienced developers who are familiar with x86 intrinsic functions may want to manually vectorize their KME function and BKM function for better performance. 

H2Pack provides a file `src/include/x86_intrin_wrapper.h` and a set of vector wrapper functions (VWF) to help you manually vectorize your KME function and BKM function.

 `x86_intrin_wrapper.h` will: 

* Detect and select the newest AVX series instruction set on your machine;
* Set two macros `SIMD_LEN_D` and `SIMD_LEN_S` to the numbers of double / float in a SIMD lane under the selected instruction set;
* Map instruction set independent functions to intrinsic functions on the selected instruction set. 

For example, to perform vectorized multiplication for a double precision vector, you need `_mm256_mul_pd()` on AVX & AVX2 and `_mm512_mul_pd()` on AVX-512. Using VWF, you only need `vec_mul_d()`.

The beginning part in `x86_intrin_wrapper.h` lists all supported functions and their usage, please read it carefully before using VWF. 

For BKM functions, H2Pack guarantees that:

* `n{0,1}` are multiples of SIMD_LEN_{S, D};
* The lengths of `x\_{in,out}\_{0,1}` are multiples of (SIMD_LEN_{S,D} * H2Pack->krnl\_dim);
* The addresses of `coord{0,1}`, `x\_{in,out}\_{0,1}` are aligned to (SIMD_LEN_{S,D} * sizeof(DTYPE)).

Therefore, you don't need to handle remainder loop in BKM function. 

An example BKM function using VWF for 3D Gaussian kernel:

```c
void Gaussian_3D_krnl_bimv_std(
    const DTYPE *coord0, const int ld0, const int n0,
    const DTYPE *coord1, const int ld1, const int n1,
    const void *krnl_param, 
    const DTYPE *x_in_0, const DTYPE *x_in_1, 
    DTYPE * restrict x_out_0, DTYPE * restrict x_out_1
)
{
    const DTYPE *x0 = coord0 + ld0 * 0, *x1 = coord1 + ld1 * 0;
    const DTYPE *y0 = coord0 + ld0 * 1, *y1 = coord1 + ld1 * 1;
    const DTYPE *z0 = coord0 + ld0 * 2, *z1 = coord1 + ld1 * 2;
    const DTYPE *krnl_param_ = (DTYPE*) krnl_param;
    const DTYPE l = krnl_param_[0];
    const vec_d l_v = vec_set1_d(l);
    const DTYPE zero_v = vec_zero_d();
    for (int i = 0; i < n0; i++)
    {
        vec_d sum_iv = zero_v;
        const vec_d x0_iv = vec_bcast_d(x0 + i);
        const vec_d y0_iv = vec_bcast_d(y0 + i);
        const vec_d z0_iv = vec_bcast_d(z0 + i);
        const vec_d x_in_1_iv = vec_bcast_d(x_in_1 + i);
        for (int j = 0; j < n1; j += SIMD_LEN)
        {
            // Calculate dx, dy, dz, and r2 = dx^2 + dy^2 + dz^2
            vec_d dx_v = vec_sub_d(x0_i0v, vec_load_d(x1 + j));
            vec_d dy_v = vec_sub_d(y0_i0v, vec_load_d(y1 + j));
            vec_d dz_v = vec_sub_d(z0_i0v, vec_load_d(z1 + j));
            vec_d r2_v = vec_mul_d(dx_v, dx_v);
            r2_v = vec_fmadd(dy_v, dy_v, r2_v);
            r2_v = vec_fmadd(dz_v, dz_v, r2_v);
            
            // Calculate kval = exp(-l * r2)
            vec_d tmp_v  = vec_fnmadd_d(l_v, r2_v, zero_v);
            vec_d kval_v = vec_exp_d(tmp_v);
            
            // Multiply kval with x_in_0[j] and accumulate the result
            sum_iv = vec_fmadd_d(r2_v, vec_load_d(x_in_0 + j), sum_iv);
            
            // Multiply kval with x_in_1[i] and update x_out_1[j]
            vec_d x_out_1_jv = vec_load_d(x_out_1 + j);
            x_out_1_jv = vec_fmadd_d(x_in_1_iv, r2_v, x_out_1_jv);
            vec_store_d(x_out_1 + j, x_out_1_jv);
        }
        x_out_0[i] += vec_reduce_add_d(sum_iv);
    }
}
```

