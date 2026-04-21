clc             %Clears the command window
close(gcf)      %Closes open figures
%% 
%% Define parameter space according to your DMD and its aberrations
Nx = 1920               ; % number of pixels
Ny = 1080;
dx = 5.4e-6               ; % size of each pixel
dy = sqrt(2)*5.4e-6;
[X,Y,Rho,Phi] = optics.Grid(Nx,Ny,dx,dy);
[x,y,rho,phi] = optics.Grid(Nx/2,Ny,dx,dy);
Ly = Ny*dy;
l = 4;
p = 4;
UA  = optics.LG(X,Y,l,p,1,0.4e-3);
 % Define Aberration Correction
indices = {[2 0],[2 2],[1 1],[1 -1],[2 -2]}; %You may include more that you think you need
scoeff = [0 1.5 0 0 0];  %This is the coefficient of each zernike you included above
scorr = zeros(Ny,Nx/2);
for kz = 1:length(scoeff)
    nz = indices{1,kz}(1);
    mz = indices{1,kz}(2);
    scorr = scorr + scoeff(kz).*optics.Zernike2_sterling(nz,mz,rho,phi,Ly/2);
end
abb_r = exp(1i.*scorr);

scoeff = [0 1.5 -0.5 2 0];  %This is the coefficient of each zernike you included above
scorr2 = zeros(Ny,Nx/2);
for kz = 1:length(scoeff)
    nz = indices{1,kz}(1);
    mz = indices{1,kz}(2);
    scorr2 = scorr2 + scoeff(kz).*optics.Zernike2_sterling(nz,mz,rho,phi,Ly/2);
end
abb_l = exp(1i.*scorr2);


% Check pol
%Gratings only change if the overlap between H and V is not good
gxA = -14.05e3;
gyA = 25e3;
gxB = -14e3;
gyB = 24.9e3;
phase = 5 ; % 0-10, Correction phase for interferometer, change until D matches sim
UA(:,:) = 1;
UA(:,961:1920) = 1*exp(1j*phase*pi/20);

HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,2)
pause(0.5)
%% SHIFTS left section
leftx = 0;
lefty = -300;
[x,y,rho_l,phi_l] = optics.Moving_Grid(Nx/2,Ny,leftx,lefty,dx,dy);

left = (1*exp(1j* 1* (phi_l)) +  exp(1j*-1*phi_l))/(2);
right = 0;
      
HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(right, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,2)

%% SHIFTS right section
rightx = -100;
righty = -75;
[x,y,rho_r,phi_r] = optics.Moving_Grid(Nx/2,Ny,rightx,righty,dx,dy);

left = 0;
right = ((1*exp(1j*1*phi_r)) +  exp(1j* -1* phi_r))/(2); %Add and remove the negative to change axis you are aligning
      
HolA = optics.DMD_Hol(left, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,2)

%% Record the correction phase and the shifts between each hologram. You will use them throughout the experiment