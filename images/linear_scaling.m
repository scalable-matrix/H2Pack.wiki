npt = [1, 2, 4, 8, 16];
xtick_labels = {'1', '2', '4', '8', '16'};

Coulomb_build  = [0.153, 0.285, 0.577, 1.039, 1.988];
Coulomb_matvec = [0.022, 0.052, 0.135, 0.265, 0.541];
Coulomb_memory = [  160,   323,   768,  1403,  2730];


Gaussian_build  = [ 1.72,  2.92,  6.23, 12.81, 20.33];
Gaussian_matvec = [0.102, 0.268, 0.578, 1.132, 2.652];
Gaussian_memory = [  510,  1067,  2218,  4491,  8878];

Stokes_build  = [ 2.61,  5.53, 11.89, 20.85, 44.86];
Stokes_matvec = [0.135, 0.234, 0.513, 0.973, 2.163];
Stokes_memory = [ 1483,  3400,  7104, 12871, 28211];

%%
fig = figure('DefaultAxesFontSize', 12);
set(fig, 'position', [10, 10, 600, 450]);
yyaxis left
loglog(npt, Coulomb_build,  'r-*'), hold on
loglog(npt, Coulomb_matvec, 'g-o'), hold on
ylabel('Time (seconds)')
hold off
yyaxis right
loglog(npt, Coulomb_memory, 'b-d')
ylabel('Memory (MB)')
xlabel('Number of points \times 10^5')
legend('build', 'matvec', 'memory', 'Location', 'northwest')
grid on
title('3D Coulomb Kernel')
xticks(npt), xticklabels(xtick_labels)

%%
fig = figure('DefaultAxesFontSize', 12);
set(fig, 'position', [10, 10, 600, 450]);
yyaxis left
loglog(npt, Gaussian_build,  'r-*'), hold on
loglog(npt, Gaussian_matvec, 'g-o'), hold on
ylabel('Time (seconds)')
hold off
yyaxis right
loglog(npt, Gaussian_memory, 'b-d')
ylabel('Memory (MB)')
xlabel('Number of points \times 10^5')
legend('build', 'matvec', 'memory', 'Location', 'northwest')
grid on
title('3D Gaussian Kernel')
xticks(npt), xticklabels(xtick_labels)

%%
fig = figure('DefaultAxesFontSize', 12);
set(fig, 'position', [10, 10, 600, 450]);
yyaxis left
loglog(npt, Stokes_build,  'r-*'), hold on
loglog(npt, Stokes_matvec, 'g-o'), hold on
ylabel('Time (seconds)')
hold off
yyaxis right
loglog(npt, Stokes_memory, 'b-d')
ylabel('Memory (MB)')
xlabel('Number of points \times 10^5')
legend('build', 'matvec', 'memory', 'Location', 'northwest')
grid on
title('3D Stokes Kernel')
xticks(npt), xticklabels(xtick_labels)