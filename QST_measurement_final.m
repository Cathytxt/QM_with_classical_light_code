clc             %Clears the command window
close(gcf)      %Closes open figures
Nx = 1920               ; % number of pixels
Ny = 1080;
dx = 5.4e-6               ; % size of each pixel
dy = sqrt(2)*5.4e-6;
[X,Y,Rho,Phi] = optics.Grid(Nx,Ny,dx,dy);
[x,y,rho,phi] = optics.Grid(Nx/2,Ny,dx,dy);
Ly = Ny*dy;
%% CAMERA SETTINGS
vid = videoinput('pointgrey', 1, 'F7_Mono8_1928x1448_Mode0');  % Adjust based on your format and camera
src = getselectedsource(vid);

% Initial exposure and gain values
src.Exposure = 0;  % Adjust starting value for your camera
src.Gain = 0;
src.Shutter = 10;
% src.Brightness = 0;
% src.Sharpness = 0;
% src.Gamma = 0.5;
% src.Framerate = 5;
% Set image resolution
vid.FramesPerTrigger = 1;
triggerconfig(vid, 'manual');
start(vid);

% Define saturation threshold (percent)
max_saturation_percent = 1;

% Initialize saturation
saturated_percent = 100;

% Loop: adjust exposure to reduce saturation
while saturated_percent > max_saturation_percent
    trigger(vid);
    img = getdata(vid, 1);

    % Check saturation (assuming 8-bit image)
    saturated_pixels = sum(img(:) >= 255);
    saturated_percent = 100 * saturated_pixels / numel(img);

    fprintf('Exposure: %.2f | Saturated Pixels: %.2f%%\n', src.Exposure, saturated_percent);

    % Reduce exposure if too saturated
    if saturated_percent > max_saturation_percent
        src.Exposure = src.Exposure - 1;
        pause(0.2);  % Allow camera to settle
    end
end
outputFolder1 = 'C:\Users\Admin\Documents\Cathy\Data\Fianl_results\20 Mar\QST\qwp 225\';  % Change path
if ~exist(outputFolder1, 'dir')
    mkdir(outputFolder1);
end

% Base name for files
baseFileName = 'PH';
orthfilename = 'l';
Locations = {'R\','L\','H\','V\','D\','A\'};


%% SHIFTS
leftx = 0;
lefty = -150;
rightx = -100;
righty = -75;
phase = -10;
[x,y,rho_l,phi_l] = optics.Moving_Grid(Nx/2,Ny,leftx,lefty,dx,dy);
[x,y,rho_r,phi_r] = optics.Moving_Grid(Nx/2,Ny,rightx,righty,dx,dy);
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

%% MEASURE R        

it = 0;
outputFolder = fullfile(outputFolder1,Locations{1});
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

for i = [0,0,0,1,2,-1]
    if it==0
        right = 1*exp(1j*phi_l*1);
        left =  1*exp(1j*pi/2)*exp(1j*phi_r*1)*exp(1j*phase*pi/20);        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1);
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, 1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    elseif it==1
        right = 1*exp(1j*phi_l*-1);
        left = 1*exp(1j*pi/2)*exp(1j*phi_r*-1)*exp(1j*phase*pi/20);         
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, -1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    else 
        
        right = (1*exp(1j*1*phi_l) +exp(1j*i*pi/2)*exp(1j*-1*phi_l));
        left = 1*exp(1j*pi/2)*(exp(1j*1*phi_r) +exp(1j*i*pi/2)*exp(1j*-1*phi_r))*exp(1j*phase*pi/20);        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', baseFileName, i));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    end
end

%% MEASURE L
it = 0;
outputFolder = fullfile(outputFolder1,Locations{2});
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

for i = [0,0,0,1,2,-1]
    if it==0
        right = 1*exp(1j*phi_l*1);
        left = -1*exp(1j*pi/2)*exp(1j*phi_r*1)*exp(1j*phase*pi/20);         
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, 1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    elseif it==1
        right =1*exp(1j*phi_l*-1);
        left =-1*exp(1j*pi/2)*exp(1j*phi_r*-1)*exp(1j*phase*pi/20);         
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, -1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    else 
        right = (1*exp(1j*1*phi_l) +exp(1j*i*pi/2)*exp(1j*-1*phi_l));
        left = -1*exp(1j*pi/2)*(exp(1j*1*phi_r) +exp(1j*i*pi/2)*exp(1j*-1*phi_r))*exp(1j*phase*pi/20);          
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', baseFileName, i));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    end
end
%% MEASURE H
it = 0;
outputFolder = fullfile(outputFolder1,Locations{3});
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end

for i = [0,0,0,1,2,-1]
     if it==0
        right = 1*exp(1j* 1* phi_l);
        left =0;        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, 1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    elseif it==1
        right = 1*exp(1j* -1* phi_l);
        left =0;       
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, -1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
     else
        right =(1*exp(1j* 1* phi_l) + exp(1j*i*pi/2)* exp(1j*-1*phi_l));
        left = 0;         
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', baseFileName, i));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    end
end
%% MEASURE V
it = 0;
outputFolder = fullfile(outputFolder1,Locations{4});
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end
for i = [0,0,0,1,2,-1]
    if it==0
        right = 0;
        left = (1*exp(1j* 1* phi_r));        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, 1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    elseif it==1
        right = 0;
        left = (1*exp(1j* -1* phi_r));        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, -1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    else 
        right = 0;
        left = ((1*exp(1j*1*phi_r) + exp(1j*i*pi/2)* exp(1j* -1* phi_r)));        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', baseFileName, i));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    end
end
%% MEASURE D
it = 0;
outputFolder = fullfile(outputFolder1,Locations{5});
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end
for i = [0,0,0,1,2,-1]
    if it==0
        right = 1*exp(1j* 1* phi_l);
        left = 1*exp(1j*phi_r)*exp(1j*phase*pi/20);          
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);   
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, 1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    elseif it==1
        right = 1*exp(1j* -1* phi_l);
        left = (1*exp(1j* -1* phi_r))*exp(1j*phase*pi/20);         
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, -1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    else 
        right = (1*exp(1j* 1* phi_l) + exp(1j*i*pi/2)* exp(1j*-1*phi_l));
        left =((1*exp(1j*1*phi_r) + exp(1j*i*pi/2)* exp(1j* -1* phi_r)))*exp(1j*phase*pi/20);        
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', baseFileName, i));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    end
end
%% MEASURE A
it = 0;
outputFolder = fullfile(outputFolder1,Locations{6});
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end
for i = [0,0,0,1,2,-1]
    if it==0
        right =1*exp(1j* 1* phi_l);
        left = ( -1*exp(1j* 1* phi_r))*exp(1j*phase*pi/20);         
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, 1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    elseif it==1
        right = 1*exp(1j* -1* phi_l);
        left = (-1*exp(1j* -1* phi_r))*exp(1j*phase*pi/20);          
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', orthfilename, -1));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    else 
        right = (1*exp(1j* 1* phi_l) + exp(1j*i*pi/2)* exp(1j*-1*phi_l));
        left = (-(1*exp(1j*1*phi_r) + exp(1j*i*pi/2)* exp(1j* -1* phi_r)))*exp(1j*phase*pi/20);       
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1)
        pause(0.5);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder, sprintf('%s_%03d.png', baseFileName, i));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', it, fileName);
        it = it + 1;  % Increment iteration counter
    end
end
stop(vid);
delete(vid);
clear vid;