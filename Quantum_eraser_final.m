clc             %Clears the command window
close(gcf)      %Closes open figures
Nx = 1920               ; % number of pixels
Ny = 1080;
dx = 5.4e-6               ; % size of each pixel
dy = sqrt(2)*5.4e-6;
[X,Y,Rho,Phi] = optics.Grid(Nx,Ny,dx,dy);
[x,y,rho,phi] = optics.Grid(Nx/2,Ny,dx,dy);
Ly = Ny*dy;

gxA = -14.25e3;
gyA = 24.9e3;
gxB = -13.9e3;
gyB = 25e3;
%% CAMERA SETTINGS
vid = videoinput('pointgrey', 1, 'F7_Mono8_1928x1448_Mode0');  % Adjust based on your format and camera
src = getselectedsource(vid);

% Initial exposure and gain values
src.Exposure = 0;  % Adjust starting value for your camera
src.Gain = 0;
src.Shutter = 66;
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

%% 
% Folder to save images
outputFolder = 'C:\Users\Admin\Documents\Cathy\Data\Fianl_results\24 Mar\Quantum eraser measurements\Radial\';  % Change path
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end
% Base name for files
baseFileName = 'I';
orthfilename = 'l';
Paths = {'R','L','H','V','D','A'};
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


%% MEASURE H
gxA = -14.3e3;
gyA = 25e3;
gxB = -13.9e3;
gyB = 25e3;

leftx = 0;
lefty = -150;
rightx = -100;
righty = -75;
phase = 20;

UA = ones(Ny,Nx);
UA(:,1:960) = 0;
UA(:,961:1920) = 1;
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5)
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{3}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 1, fileName);


%% MEASURE V

UA(:,:) =1;
UA(:,960:1920) = 0;

HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{4}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 2, fileName);
%% MEASURE D

UA(:,:) = 1;
UA(:,960:1920) =1*exp(1j*phase*pi/20);
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{5}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 3, fileName);

%% MEASURE A

UA(:,:) = -1;
UA(:,960:1920) =1*exp(1j*phase*pi/20);
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{6}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 4, fileName);

%% MEASURE R
UA(:,:) =  exp(1j*pi/2)*1 ;
UA(:,960:1920) = 1*exp(1j*phase*pi/20);
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{1}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 5, fileName);


%% MEASURE L
UA(:,:) = -1*exp(1j*pi/2);
UA(:,960:1920) = 1*exp(1j*phase*pi/20);
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{2}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 6, fileName);



%% Add qwp at 45
%% measure H
outputFolder = 'C:\Users\Admin\Documents\Cathy\Data\Fianl_results\24 Mar\Quantum eraser measurements\Radial\after qwp\';  % Change path
if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end
% Base name for files
baseFileName = 'I';
orthfilename = 'l';
Paths = {'R','L','H','V','D','A'};
UA = ones(Ny,Nx);
UA(:,1:960) = 1/(2*sqrt(2));
UA(:,961:1920) =  1/(2*sqrt(2));
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5)
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{3}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 1, fileName);


%% MEASURE V

UA(:,1:960) = 1/(2*sqrt(2))*1j;
UA(:,961:1920) =  -1/(2*sqrt(2))*1j;

HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{4}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 2, fileName);
%% MEASURE D

UA(:,:) = 1/(2*sqrt(2)) + 1/(2*sqrt(2))*1j;
UA(:,960:1920) =( 1/(2*sqrt(2)) - 1/(2*sqrt(2))*1j )* exp(1j*phase*pi/20);
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{5}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 3, fileName);

%% MEASURE A

UA(:,:) = 1/(2*sqrt(2)) - 1/(2*sqrt(2))*1j;
UA(:,960:1920) =( 1/(2*sqrt(2)) + 1/(2*sqrt(2))*1j )* exp(1j*phase*pi/20);
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{6}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 4, fileName);

%% MEASURE R
UA(:,:) = 0;
UA(:,960:1920) =1;
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{1}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 5, fileName);


%% MEASURE L
UA(:,:) = 1;
UA(:,960:1920) =0;
HolA = optics.DMD_Hol(UA(:,1:960).*abb_l, x, y, gxA, gyA, 0, 1)';
HolB = optics.DMD_Hol(UA(:,961:1920).*abb_r, x, y, gxB, gyB, 0, 1)';
Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
Hol(:,1:960) = HolA;
Hol(:,961:1920) = HolB;
optics.Fullscreen(Hol,1)
pause(0.5);
img = getsnapshot(vid);  % Capture a frame
fileName = fullfile(outputFolder, sprintf('%s_%s.png', baseFileName, Paths{2}));
imwrite(img, fileName);  % Save image as PNG
fprintf('Saved image %d to %s\n', 6, fileName);




% alpha = {0, pi/4, pi/8, 3*pi/8}; %Maximum Visibility
% %alpha = {0, pi/4, pi/8, 3*pi/8};
% Paths = {'I_H\','I_V\','I_D\','I_A\'};
% for i = 1:1:4
%     outputFolder2 = fullfile(outputFolder,Paths{i});
%     if ~exist(outputFolder2, 'dir')
%         mkdir(outputFolder2);
%     end
%     % H = cos(2*alpha{i})*(1*exp(1j* 1* phi_l) + exp(1j*-1*phi_l)*exp(2*1j*k*pi/40)) +sin(2*alpha{i})*(1*exp(1j* 1* phi_l) - exp(1j*-1*phi_l)*exp(2*1j*k*pi/40));
%     for theta = 0:1:40
%         % H = cos(2*alpha{i})*(1*exp(1j* 1* phi_l) + exp(1j*-1*phi_l)*exp(4*1j*theta*pi/40)) +sin(2*alpha{i})*(1*exp(1j* 1* phi_l) - exp(1j*-1*phi_l)*exp(4*1j*theta*pi/40));
%         % right = H;
%         % V = sin(2*alpha{i})*(1*exp(1j* 1* phi_r) + exp(1j*-1*phi_r)*exp(4*1j*theta*pi/40)) -cos(2*alpha{i})*(1*exp(1j* 1* phi_r) - exp(1j*-1*phi_r)*exp(4*1j*theta*pi/40));
%         % left = V*exp(1j*phase*pi/20);
%         UA(:,1:960) = 1/(2*sqrt(2))(O);
%         UA(:,961:1920) =  -1/(2*sqrt(2))*1j;
% 
%         H = 
%         HolA = optics.DMD_Hol(left, x, y, gxA, gyA, 0, 1)';
%         HolB = optics.DMD_Hol(right, x, y, gxB, gyB, 0, 1)';
%         Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
%         Hol(:,1:960) = HolA;
%         Hol(:,961:1920) = HolB;
%         optics.Fullscreen(Hol,1);
%         pause(0.2);
%         % img = getsnapshot(vid);  % Capture a frame
%         % % img_scaled = mat2gray(img);           % Normalize to [0,1]
%         % % img  = uint8(255 * img_scaled); % Convert to uint8
%         % fileName = fullfile(outputFolder2, sprintf('%s_%03d.png', baseFileName, k));
%         % imwrite(img, fileName);  % Save image as PNG
%         % fprintf('Saved image %d to %s\n', k, fileName);
%     end
%     pause(0.5);
% end
%%

[x,y,rho_l,phi_l] = optics.Moving_Grid(Nx/2,Ny,leftx,lefty,dx,dy);
[x,y,rho_r,phi_r] = optics.Moving_Grid(Nx/2,Ny,rightx,righty,dx,dy);

% alpha = {0, pi/4, pi/8, 3*pi/8}; %Maximum Visibility
%alpha = {0, pi/4, pi/8, 3*pi/8};
% Paths = {'I_H\','I_V\','I_D\','I_A\'};
for i = 0:1:10
    outputFolder2 = fullfile(outputFolder,sprintf('alpha_%03d',  i));
    if ~exist(outputFolder2, 'dir')
        mkdir(outputFolder2);
    end
    alpha  = i*pi/40;
    for k = 0:1:10
        theta = k*pi/5;
        UA = zeros(Ny, Nx);
        UA(:,1:960) = 1/(2*sqrt(2)) *(cos(alpha)*exp(-1j*phi_l) + 1j*sin(alpha)*exp(-2j*theta)*exp(1j*phi_l));
        UA(:,961:1920) = 1/(2*sqrt(2)) *(cos(alpha)*exp(-1j*phi_r) - 1j*sin(alpha)*exp(-2j*theta)*exp(1j*phi_r))*exp(1j*phase*pi/20);
        left = UA(:,1:960);
        right = UA(:,961:1920);
        HolA = optics.DMD_Hol(left.*abb_l, x, y, gxA, gyA, 0, 1)';
        HolB = optics.DMD_Hol(right.*abb_r, x, y, gxB, gyB, 0, 1)';
        Hol =  optics.DMD_Hol(UA, X, Y, gxA, gyA, 0, 1)';
        Hol(:,1:960) = HolA;
        Hol(:,961:1920) = HolB;
        optics.Fullscreen(Hol,1);
        pause(0.2);
        img = getsnapshot(vid);  % Capture a frame
        fileName = fullfile(outputFolder2, sprintf('theta_%03d.png', k));
        imwrite(img, fileName);  % Save image as PNG
        fprintf('Saved image %d to %s\n', k, fileName);
    end
    pause(0.5);
end

%% Clean up
stop(vid);
delete(vid);
clear vid;