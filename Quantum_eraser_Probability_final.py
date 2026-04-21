# -*- coding: utf-8 -*-
"""
Created on Mon Mar 23 18:50:50 2026

@author: 2342774
"""

# -*- coding: utf-8 -*-
"""
Created on Tue Jul  1 17:53:11 2025

@author: 2342774
"""


import numpy as np
from matplotlib import pyplot as plt
from PIL import Image
import os 




#%% File_list
directory = r'G:\Other computers\My computer\Data\Fianl_results\24 Mar\Quantum eraser measurements\Radial\after qwp\\alpha_010\\'
file_names = np.sort(os.listdir(directory))


# %%Centering
img = np.array(Image.open(directory + file_names[0]))[:,:]
img[0:1,0:1] = 0
img[img<1] = 0
plt.imshow(img,cmap='jet')
plt.title('Zoom in to the beam /n Select center according to known pattern')
plt.colorbar()
center = plt.ginput(2)
plt.close()


#%% Calculating the experimental probability

counts = []
for file in file_names:
    img = np.array(Image.open(directory + file))[:,:]
    img[img<1] = 0
    img = img/np.sum(img)
    cropped_img = img[int(center[1][1])-2:int(center[1][1])+2,int(center[1][0])-2:int(center[1][0])+2]
    count = np.sum(cropped_img)/(np.shape(cropped_img)[0]* np.shape(cropped_img)[1])
    counts.append(count)
counts = counts/(max(counts))


#%% Plot the Experimental probability vs theoretical

steps = 360/len(counts)
x = np.arange(0,360, steps)
theta = np.linspace(0,360)
plt.scatter(x, counts)
plt.plot(theta, 0.5 + 0.5*np.cos(np.deg2rad(2*theta)+ np.pi/2))

