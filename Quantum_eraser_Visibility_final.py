# -*- coding: utf-8 -*-
"""
Created on Mon Mar 23 18:50:50 2026

@author: 2342774
"""

import numpy as np
from matplotlib import pyplot as plt
from PIL import Image
import os 

#%%
# =============================================================================
# In this script, you measure and plot the visibility vs alpha
# =============================================================================
#%% File_list
directory = r'G:\Other computers\My computer\Data\Fianl_results\24 Mar\Quantum eraser measurements\Radial\after qwp\\' # Location of your data
file_names = np.sort(os.listdir(directory+'\\alpha_000\\')) #List of files
Matrix = [] # Empty matrix to save your counts

# %%Centering Select the on-axis centre
img = np.array(Image.open(directory + '\\alpha_005\\' + file_names[0]))[:,:]
img[0:1,0:1] = 0
img[img<1] = 0
plt.imshow(img,cmap='jet')
plt.title('Zoom in to the beam \n Select center according to known pattern')
plt.colorbar()
center = plt.ginput(2)
plt.close()

#%% This measures the counts when changing theta. Loops through alpha 
for i in range(0,10):
    counts = []
    for file in file_names:
        img = np.array(Image.open(directory +f'\\alpha_00{i}\\'+ file))[:,:]
        img[img<1] = 0
        img = img/np.sum(img)
        cropped_img = img[int(center[1][1])-2:int(center[1][1])+2,int(center[1][0])-2:int(center[1][0])+2]
        count = np.sum(cropped_img)/(np.shape(cropped_img)[0]* np.shape(cropped_img)[1])
        counts.append(count)
    counts = counts/(max(counts))
    Matrix.append(counts)

#%% Reshapes the matrix. And calculates the visibility for each alpha

Matrix = np.array(Matrix).reshape(10,11)
Visibility =[]

for i in range(Matrix.shape[0]):
    Vis = (np.max(Matrix[i,:])-np.min(Matrix[i,:]))/(np.max(Matrix[i,:])+np.min(Matrix[i,:])) #Visibility calculation
    Visibility.append(Vis)
    
    
# Plotting the visibility vs alpha
x = np.arange(0,46,5)
alpha = np.linspace(0, 45)
plt.plot(alpha, np.abs(np.sin(np.deg2rad(2*alpha)))) # Theory
plt.scatter(x,Visibility, color = 'purple') # Experiment
plt.axes
