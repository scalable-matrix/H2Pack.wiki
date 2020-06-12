Welcome to the H2Pack wiki!

H2Pack is a high-performance, shared-memory library for constructing and operating with $\mathcal{H}^2$ matrix representations for kernel matrices. In the current version, the operations available are:

* $O(N)$ complexity $\mathcal{H}^2$ matrix representation construction of a kernel matrix
* $O(N)$ complexity $\mathcal{H}^2$ matrix-vector multiplication
* $O(N)$ complexity $\mathcal{H}^2$ matrix - dense matrix (multiple vectors) multiplication

H2Pack is written in C99 and provides a C/C++ interface. H2Pack also has experimental Python interface and MATLAB interface with restricted functionality. 

The algorithms used in H2Pack are discussed in the following papers:

* [Interpolative Decomposition via Proxy Points For Kernel Matrices](https://www.cc.gatech.edu/~echow/pubs/xing-chow-simax-2019.pdf)
* [H2Pack: High-Performance $\mathcal{H}^2$ Matrix Package for Kernel Matrices Using the Proxy Point Method]()



### Getting Started

* [Installing H2Pack](https://github.com/huanghua1994/H2Pack/wiki/Installing-H2Pack)
* [Using H2Pack in C/C++](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack-in-C-CPP)
* [Writing A Simple Kernel Function](https://github.com/huanghua1994/H2Pack/wiki/Writing-A-Simple-Kernel-Function)
* [Using H2Pack in Python](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack-in-Python)
* [Using H2Pack in MATLAB](https://github.com/huanghua1994/H2Pack/wiki/Using-H2Pack-in-MATLAB)

### Using H2Pack Efficiently

* [Using Vector Wrapper Functions in Your Kernel Function](https://github.com/huanghua1994/H2Pack/wiki/Using-VWF-in-Your-Kernel-Function)
* [Writting A Bi-Kernel Matvec (BKM) Function](https://github.com/huanghua1994/H2Pack/wiki/Writing-A-BKM-Function)

### Benchmarks

* [On a Desktop](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-On-A-Desktop)
* [On a Server](https://github.com/huanghua1994/H2Pack/wiki/Benchmarks-On-A-Server)



