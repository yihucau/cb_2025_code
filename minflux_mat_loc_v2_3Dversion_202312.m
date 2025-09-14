clear all
close all
% 指定.mat文件所在的文件夹
folder_path = 'C:\Users\root\Documents\MATLAB\colormap';
% 指定要加载的.mat文件名
mat_file_name = 'fl640_fl680_colormap_dna2.mat';
% 构建完整的文件路径
full_file_path = fullfile(folder_path, mat_file_name);
% 使用load函数加载.mat文件
load(full_file_path);

% 现在，loaded_data 中包含了.mat文件中的数据
% 获取当前文件夹下的所有.mat文件
matFiles = dir('*.mat');

% 确保文件夹中只有一个.mat文件
if length(matFiles) == 1
% 加载.mat文件
matFileName = matFiles(1).name;
load(matFileName);
tim=tim';
% 提取.mat文件名中的area+数字的组合
expr = 'area(\d+)';  % 使用正则表达式提取area+数字的组合
match = regexp(matFileName, expr, 'tokens', 'once');

if ~isempty(match)
areaNumber = str2double(match{1});

% 构建对应的变量名
locVarName = ['area', num2str(areaNumber), '_loc'];
ratioVarName = ['area', num2str(areaNumber), '_ratio'];
timeVarName = ['tim'];
%% 2d 5 3d 10
x=itr.gvx(:,10);
y=itr.gvy(:,10);
z=itr.dmz(:,10);
% 将向量中的每个元素除以3e-9并向下取整，得到归后的值
classified_x = floor(x / 3e-9);
classified_y = floor(y / 3e-9);
classified_z = floor(z / 3e-9);
classified_x = classified_x-min(classified_x);
classified_y = classified_y-min(classified_y);
classified_z = classified_z-min(classified_z);

% 获取数据
eval([locVarName, ' = [classified_x, classified_y, classified_z];']);
eval([ratioVarName, ' = itr.dcr(:, 10);']);
eval([timeVarName, ' = tim;']);

% 绘制 3D 散点图
locData= [classified_x, classified_y, classified_z];
timData=tim;
figure;
scatter3(locData(:, 1), locData(:, 2), locData(:, 3), 3, timData, 'filled');
axis equal;
% 添加标签
xlabel('X(nm)');
ylabel('Y(nm)');
zlabel('Z(nm)');
title(['Scatter Plot for area', num2str(areaNumber), ' with Time Color']);

figure;
scatter3(locData(:, 1)*3, locData(:, 2)*3, locData(:, 3)*3, 10, itr.dcr(:, 10), 'filled','MarkerFaceAlpha', 0.5);
% 设置当前颜色映射
colormap(fl640_fl680_3);
% 添加标签
xlabel('X(nm)');
ylabel('Y(nm)');
zlabel('Z(nm)');
axis equal;
set(gcf,'color','white'); %窗口背景白
colordef white; %2D/
savefig(['area', num2str(areaNumber), '_2c_raw.fig'] )

figure;
scatter3(locData(:, 1)*3, locData(:, 2)*3, locData(:, 3)*3, 10, locData(:, 3)*3, 'filled','MarkerFaceAlpha', 0.2);
% 设置当前颜色映射
 % 添加标签
xlabel('X(nm)');
ylabel('Y(nm)');
zlabel('Z(nm)');
axis equal;
set(gcf,'color','white'); %窗口背景白
colormap 'jet'
colordef white; %2D/
savefig(['area', num2str(areaNumber), '_raw.fig'] )





% 保存 loc, ratio 和 time 数据到一个.mat文件
save(['area', num2str(areaNumber), '_loc_time.mat'], locVarName, ratioVarName, timeVarName);
else
disp('File name does not match the expected pattern.');
end
else
disp('There should be only one .mat file in the folder.');
end
