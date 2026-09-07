clc
clear all
close all

G = tf([9.28], [1 2.81 15.63], 'InputDelay', 1.15);

Group1 = stepDataOptions('StepAmplitude', 15); % Setting the step amplitude directly in stepDataOptions

figure;
hold on;
step(G, 0:0.1:20, Group1); % Reordering the arguments for step function
