H2Pack can read an H2 matrix from a pair of files, and similarly write an
H2 matrix to a pair of files.  This functionality can be used to exchange
H2 matrices between different H2 matrix packages. Below, the file storage
format is described.  *This is a proposed format and is subject to change.*

See the examples directory for examples of XXXX

### Overview

An H2 matrix is stored in two files: the metadata of the H2 matrix is
stored in a JavaScript Object Notation (JSON) file, and the H2 matrix
components are stored in a binary file. The JSON file describes the
structure of the H2 matrix and is text-based and human-readable, while the
binary file stores the floating point values of the H2 matrix components.

Some H2 matrix packages may have special functionality and a third file
could be used to support this functionality. For example, a third file
could be used to store the coordinates of the points associated with a
kernel matrix.

The format described below is for general, nonsymmetric H2 matrices.
Some simplifications, also described below, can be used for symmetric
H2 matrices.

### Data types

In both the JSON file and the binary file:

* Indices are 0-based;
* 4-byte signed integer is used for integer data;
* 8-byte floating point is used for floating point data.

### Notation

An H2 matrix is composed of the following.

1. Two partition trees that hierarchically partition the row and column indices of the matrix. 
(Only one partition tree is needed for symmetric H2 matrices.)

2. Basis matrices for matrix rows, i.e., *U<sub>i</sub>* for each leaf node *i* and *R<sub>i</sub>* for each nonleaf node *i*. The nested basis matrices *U<sub>i</sub>* for a nonleaf node *i* with children *i<sub>1</sub>, i<sub>2</sub>, ..., i<sub>s</sub>* are not explicitly formed and are defined as 

   *U<sub>i</sub> = diag(U_{i<sub>1</sub>}, U_{i<sub>2</sub>}, ..., U_{i<sub>s</sub>}) R<sub>i</sub>*

3. Basis matrices for matrix columns, i.e., *V<sub>j</sub>* for each leaf node *j* and *S<sub>j</sub>* for each nonleaf node  *j*. The nested basis matrices *V<sub>j</sub>* for a nonleaf node  *j* with children *j<sub>1</sub>, j<sub>2</sub>, ..., j<sub>s</sub>* are not explicitly formed and are defined as 

   *V<sub>j</sub> = diag(V_{j<sub>1</sub>}, V_{j<sub>2</sub>}, ..., V_{j<sub>s</sub>}) S<sub>j</sub>

   For symmetric matrices, the basis matrices for the rows and for the columns are the same, and thus only one set of basis matrices is needed.

4. Intermediate blocks *B<sub>ij</sub>*.

5. Inadmissible blocks *D<sub>ij</sub>*.



The H2 matrix *A* is split into two (or three) types of blocks:

1. Inadmissible blocks *D<sub>ij</sub>=A<sub>ij</sub>* stored in dense form;

2. Admissible blocks *A<sub>ij</sub>* approximated in low-rank form as *U<sub>i</sub> B<sub>ij</sub> V<sub>j</sub><sup>T</sup>*;

3. (optional) Partially admissible blocks *A<sub>ij</sub>* approximated as *B<sub>ij</sub> V<sub>j</sub><sup>T</sup>* or *U<sub>i</sub> B<sub>ij</sub>* where *B<sub>ij</sub>* is computed in a different way than *B<sub>ij</sub>* for admissible blocks.

   Note: Partially admissible blocks are a special subset of low-rank blocks in H2 format. Such blocks could appear when applying a nonsymmetric admissibility condition to identify low-rank blocks. For example, when using the admissibility condition in FMM, there can be a block  *A<sub>ij</sub>* where box  *i*  is admissible to box  *j*  but not the other way around. In this case,  *A<sub>ij</sub>*  is approximated as *B<sub>ij</sub> V<sub>j</sub><sup>T</sup>* sharing the basis matrix *V<sub>j</sub>* with node *j* but not that with node *i*. (This approximation corresponds to the S2M->M2M->M2L operation in FMM). 

   If partially admissible blocks are not used, then all low-rank blocks in the H2 matrix are treated as typical admissible blocks. For more details, please refer to:
   
   [ H. Huang, X. Xing, and E. Chow, [H2Pack: High-performance H2 matrix package for kernel matrices using the proxy point method](https://www.cc.gatech.edu/~echow/pubs/h2pack.pdf), _ACM Transactions on Mathematical Software_, 47(1), Article 3 (2020).]


*Remark*: If the H2 matrix is symmetric, we have the following properties:

- The two partition trees are the same
- The row basis matrices *U<sub>i</sub>/R<sub>i</sub>* are the same as the corresponding column basis matrices  *V<sub>i</sub>/S<sub>i</sub>*
- *B<sub>ij</sub> = B<sub>ji</sub><sup>T</sup>*
- *D<sub>ij</sub> = D<sub>ji</sub><sup>T</sup>*



### Example

Below shows a symmetric H2 matrix with a 4-level binary partition tree.

[[images/partition.png]]

On the left is a 4-level partition tree for the partitioning of rows in this H2 matrix. This partition tree is also shared for the partitioning of columns since we assume the matrix is symmetric.  All the red blocks are inadmissible blocks  *D<sub>ij</sub>* (see the example of D_{8,9} in the plot). All the green blocks are the admissible blocks and are to be compressed in low-rank form *A<sub>ij</sub> = U<sub>i</sub> B<sub>ij</sub> U<sub>j</sub><sup>T</sup>* (see the example of (A_{3,5}) in the plot).  

In this example, all the stored components are: 

1. the partition tree for both rows and columns.  XXX
2. basis matrices *U_7,U_8,U_9,U_{10},U_{11}, U_{12}, U_{13}, U_{14}*, and *R<sub>3</sub>, R<sub>4</sub>, R<sub>5</sub>, R_6*;
3. inadmissible blocks *D_{7,7}, D_{8,8}, ..., D_{14,14}, D_{7,8}, D_{8,9}, ..., D_{13,14}*;
4. intermediate blocks *B_{7,9}, B_{7,10}, B_{8,10}, B_{9,11}, B_{9, 12}, B_{10, 12}, B_{11, 13}, B_{11, 14}, B_{12, 14}* and *B_{3,5}, B_{3,6}, B_{4,6}*. 

Note that blocks *D<sub>ij</sub>* and
*B<sub>ij</sub>* that are made redundant
by symmetry are not stored. Either one of the pair of symmetric blocks
can be stored.


## A. Metadata JSON file

The metadata JSON file describes the structure of an H2 matrix. It has 18 JSON name/value pairs. In the following list, each bold word is the name of a name/value pair in the JSON file, and is followed by the description of its value(s) and requirements.

#### 1. nrow_matrix

Value: Number of rows of the H2 matrix.

Requirement: Positive integer.  

#### 2. ncol_matrix

Value: Number of columns of the H2 matrix.

Requirement: Positive integer.  

#### 3. is_symmetric

Value: Whether the H2 matrix is symmetric.

Requirement: 0 (nonsymmetric) or 1 (symmetric).

Note: If the H2 matrix is symmetric, only one partition tree and one set of basis matrices (U<sub>i</sub>/R<sub>i</sub>) are stored in the file used for both rows and columns of the matrix. Due to the symmetry *B<sub>ji</sub> = B<sub>ij</sub><sup>T</sup>* and *D<sub>ji</sub> = D<sub>ji</sub><sup>T</sup>*, only one of the two blocks *B<sub>ij</sub>* *(D<sub>ij</sub>)* and *B<sub>ji</sub>* *(D<sub>ji</sub>)*  for each pair *(i,j)* is stored in this file. There is no specific restriction on which one of the two will be stored.

#### 4. num_node_row

Value: Number of nodes in the partition tree for matrix rows. 

Requirement: Positive integer. 

#### 5. num_node_col

Value: Number of nodes in the partition tree for matrix columns. 

Requirement: Positive integer. 

#### 6. root_node_row

Value: Index of the root node in the partition tree for matrix rows. 

Requirement: Non-negative integer, 0 <= `root_node_row` < `num_node_row`.

#### 7. root_node_col

Value: Index of the root node in the partition tree for matrix column. 

Requirement: Non-negative integer, 0 <= `root_node_col` < `num_node_col`.

#### 8. num_level_row

Value: Number of levels in the partition tree for matrix rows

Requirement: Non-negative integer.

Note: The root node is on level 0, the children of the root is on level 1, and so on. The bottom level is indexed by`num_level_row-1` .

#### 9. num_level_col

Value: Number of levels in the partition tree for matrix columns

Requirement: Non-negative integer.

#### 10. nodes_row

Value: JSON object array, of size `num_node_row`. Each object has 6 name/value pairs describing a node in the partition tree for matrix rows. Each node is associated with a contiguous cluster of rows of the stored matrix.

1. **index**

   Value: Index of the node.

   Requirement: Non-negative integer, 0 <= `index` < `num_node`.

2. **level**

   Value: Level of the node.

   Requirement: Non-negative integer, 0 <= `value` < `num_level`.

3. **cluster_head**

   Value: Index of the first row in the row subset associated with the node. 

   Requirement: Non-negative integer, 0 <= `cluster_head` <= `cluster_tail` < `nrow_matrix`. 

4. **cluster_tail**

   Value: Index of the last row in the row subset associated with the node. 

   Requirement: Non-negative integer, 0 <= `cluster_head` <= `cluster_tail` <= `nrow_matrix-1`. 

5. **num_children**

   Value: Number of children of the node.

   Requirement: Non-negative integer, 0 <= `num_children`.

6. **children**

   Value: JSON integer array, of size `num_children`, each value is the index of a child node.

   Requirement: Non-negative integer, 0 <= `index` < `num_node_row`.

#### 11. nodes_col

Value: JSON object array, of size `num_node_row`. Each object has the same 6 name/value pairs as `nodes_row` and specifies the partition tree for matrix columns. Each node is associated with a contiguous cluster of columns in the stored matrix.

Note: Not used if the H2 matrix is symmetric. 

#### 12. basis_matrices_row

Value: JSON object array, of size `num_node_row`. Each object has 3 name/value pairs describing the size information of the basis matrices 
*U<sub>i</sub>* or *R<sub>i</sub>* associated with nodes in the partition tree for matrix rows.

1. **node**

   Value: Index of the node that this U matrix is associated with.

   Requirement: Non-negative integer, 0 <= `node` < `num_node_row`.

2. **num_row**

   Value: Number of rows of the U matrix.

   Requirement: Non-negative integer.

3. **num_col**

   Value: Number of columns of the U matrix.

   Requirement: Non-negative integer. `num_col <= num_row`.

#### 13. basis_matrices_col

Value: JSON object array, of size `num_node_col`. Each object has 3 name/value pairs describing the size information of the basis matrices
*V<sub>i</sub>* or *S<sub>i</sub>*
associated with nodes in the partition tree for matrix columns.

Note: Not used if the H2 matrix is symmetric.

#### 14. num_admissible_blocks

Value: Number of admissible blocks *B<sub>ij</sub>*  stored in the binary file.

Requirement: Non-negative integer.

Note: Blocks made redundant by symmetry are not counted.

#### 15. num_inadmissible_blocks

Value: Number of inadmissible blocks *D<sub>ij</sub>* stored in the binary file.

Requirement: Non-negative integer.

Note: Blocks made redundant by symmetry are not counted.

#### 16. has_partial_adm_blocks

Value: Whether or not the stored matrix defines partially admissible blocks.

Requirement: 0 or 1.

#### 17. B_matrices

Value: JSON object array, of size `num_admissible_pair`. Each object has 5 name/value pairs describing the size information of the intermediate blocks *B<sub>ij</sub>* with all admissible node pairs.

1. **node_row**

   Value: Index of the row tree node that are associated with the rows of the B matrix.

   Requirement: Non-negative integer, 0 <= `node_row` < `num_node_row`.

2. **node_col**

   Value: Index of the column tree node that are associated with the columns of the B matrix.

   Requirement: Non-negative integer, 0 <= `node_col` < `num_node_col`.

3. **num_row**

   Value: Number of rows of the B matrix.

   Requirement: Non-negative integer.

4. **num_col**

   Value: Number of columns of the B matrix.

   Requirement: Non-negative integer.

5. **is_part_adm**

   Value: Whether this admissible node pair is defined to be partially admissible.

   Requirement: 0 or 1.


#### 18. D_matrices

Value: JSON object array, of size `num_inadmissible_pair`.  Each object has 4 name/value pairs describing the information of dense inadmissible blocks D<sub>ij</sub> with all inadmissible node pairs. 

Note: For a symmetric H2 matrix, we require that the JSON file first stores the information of diagonal blocks *D_{ii}*, and then stores the information of off-diagonal blocks *D<sub>ij</sub>*. 

1. **node_row**

   Value: Index of the node that is associated with the rows of the D matrix.

   Requirement: Non-negative integer, 0 <= `node_row` < `num_node_row`.

2. **node_col**

   Value: Index of the node that are associated with the columns of the D matrix.

   Requirement: Non-negative integer, 0 <= `node_col` < `num_node_col`.

3. **num_row**

   Value: Number of rows of the D matrix.

   Requirement: Non-negative integer.

4. **num_col**

   Value: Number of columns of the D matrix.

   Requirement: Non-negative integer.



## B. Binary data file

The binary data file stores the basis matrices, B matrices, and D matrices in binary. Little Endian is used. All matrices are stored in row-major style.

#### 1. Basis matrices for matrix rows

The next section of the binary data are the basis matrices *U<sub>i</sub>/R<sub>i</sub>* for matrix rows. These basis matrices must be stored in the same order as their meta information in **basis_matrices_row** (see A.12 above).

#### 2. Basis matrices for matrix columns

The next section of the binary data are the basis matrices *V<sub>i</sub>/S<sub>i</sub>* for matrix columns. These basis matrices must be stored in the same order as their meta information in **basis_matrices_col** (see A.13 above).

Note: If the H2 matrix is symmetric, these basis matrices for matrix columns are not stored.

#### 3. B matrices

The next section of the binary data are the B matrices. The B matrices must be stored in the same order as the B matrices meta information in **B_matrices** (see A.17 above).

#### 4. D matrices

The next section of the binary data are the D matrices. The D matrices must be stored in the same order as the D matrices meta  information in **D_matrices** (see A.18 above).



## C. Optional auxiliary JSON file

An H2 matrix library can store extra information it provides, uses, or needs in an optional auxiliary JSON file. One H2 matrix library may utilize some name/value pairs or utilize none of the name/value pair in the optional auxiliary  JSON file generated by another H2 matrix library.

Below is a set of auxiliary name/value pairs that are provided and needed by H2Pack for a symmetric kernel function *K(X, X)*:

1. **dim_point**

   Value: Dimension of points. 

   Requirement: Non-negative integer.

2. **dim_kernel**

   Value: Dimension of kernel function. 

   Requirement: Non-negative integer, and `size_matrix`=`dim_point`*`dim_kernel`.

   Note: For example, the Gaussian kernel (K(x, y) = \exp(-|x-y|^2)) returns a scalar value for a pair of point and `dim_kernel` is 1; the Stokes kernel (K(x, y) = \frac{1}{|x-y|}I + \frac{(x-y)(x-y)^\intercal}{|x-y|^3}) returns a 3-by-3 matrix for a pair of points in 3-dimensional (3D) space and `dim_kernel` is 3.

3. **num_point**

   Value: Number of points. 

   Requirement: Non-negative integer. 

4. **point_coordinate**

   Value:  JSON object array, of size `num_point` x `dim_point`, coordinates of all the points. 

   Requirement: Floating point numbers.

   Note: The first `dim_point` values are the coordinate of the first point, the second `dim_point` values are the coordinate of the second point, and so on.

5. **permutation_array**

   Value:  JSON object array, of size `num_point`, permutation that reorder the point set in **point_coordinate** to match the ordering of rows/columns of the stored H2 matrix

   Requirement: A permutation vector containing 0, 1, ..., `num_point-1`

   Note: Input points are often permuted before constructing the
   H2 matrix, and the values in **cluster_head** (see A.10.3)
   and **cluster_tail** (see A.10.4) are based on the permuted
   coordinates. The i-th value of the point permutation array is the
   original point index of the i-th permuted point.

6. **skeleton_points**

   Value: JSON object array, of size `num_node`. Each object has 3 name/value pairs below that contains the skeleton point set information associated with one node. 

   - **node**

     Value: Index of the node that the skeleton point set is associated with.

     Requirement: Non-negative integer, 0 <= `node` < `num_node`.

   - **num_skeleton_point**

     Value: Number of skeleton points the set contains.

     Requirement: Non-negative integer.

   - **skeleton_point_indices**

     Value:  JSON integer array, of size `num_skeleton_point`. Each value is an index of a skeleton point.

     Requirement: these indices should be a subset of the point indices contained by the associated node.

7. **comment**

   Value: additional information on the H2 matrix such as the input parameters for constructing this H2 matrix in H2Pack, i.e., max_points_in_leaf_node, relative_accuracy, is_HSS_matrix, kernel function name, kernel function parameter, etc.

