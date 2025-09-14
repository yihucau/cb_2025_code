%% 计算atp5a MINFLUX 信号密度的分布
close all  
clear all
load area2_split_analysis.mat %% energy计算的R=300nm
load area2_loc_done.mat

% load area2_energy_analysis.mat %% energy计算的R=300nm
% load area2_locidx.mat

% 读取第一个通道
c1 = imread('area2_roi.tif', 1);  
% 读取第二个通道
c2 = imread('area2_roi.tif', 2);  

% % 垂直翻转并保存（保留16-bit深度）rot90为向左翻转 处理软件更新前的数据考虑 flipud
imwrite(flipud(c1), 'C1-area2_roi.tif', 'Compression', 'none');
imwrite(flipud(c2), 'C2-area2_roi.tif', 'Compression', 'none');

% z轴数据调整
% mask=find(centroid_all(:,3)>0&centroid_all(:,3)<900);
% centroid_all=centroid_all(mask,:);
% normalized_Free_Energy_map=normalized_Free_Energy_map(mask);

figure;%%fig1

subplot(1, 2, 1);
energy_map=normalized_Free_Energy_map'
scatter(centroid_all(:,1), centroid_all(:,2), 20, energy_map, 'filled');
% colorbar;
colormap jet;
title('Point Data and Energy Values');
xlabel('X Coordinate');
ylabel('Y Coordinate');
axis equal;

subplot(1, 2, 2);
scatter(area2_loc_(:,1)*3,area2_loc_(:,2)*3, 10, 'r', 'filled','MarkerFaceAlpha', 0.1);
title('Point Data and Energy Values');
xlabel('X Coordinate');
ylabel('Y Coordinate');
axis equal;


% %需要认为划定区域(重要)
xlim=[100, 800]; % xmin 和 xmax 是你想要显示的 x 轴范围的最小和最大值
ylim=[100, 800]; % ymin 和 ymax 是你想要显示的 y 轴范围的最小和最大值
zlim=[1200, 2500]; % ymin 和 ymax 是你想要显示的 y 轴范围的最小和最大值
% 使用逻辑索引筛选出符合范围的点
indices = centroid_all(:,1) >= xlim(1) & centroid_all(:,1) <= xlim(2) & ...
          centroid_all(:,2) >= ylim(1) & centroid_all(:,2) <= ylim(2) & ...
          centroid_all(:,3) >= zlim(1) & centroid_all(:,3) <= zlim(2);

% 创建新的矩阵centroids_new，包含符合条件的点
centroids_new = centroid_all(indices, :);
energy_map=energy_map(indices, :);

figure;%%fig2
scatter(centroids_new(:,1), centroids_new(:,2), 50, energy_map, 'filled');
colormap jet;
% title('Local density map of atp5a');
xlabel('x(nm)');
ylabel('y(nm)');
axis equal;
set(gcf,'color','white'); %窗口背景白色
colordef white; %2D/3D图背景黑色
hold on;
% 3. 找到几何中心
centroid(1) = min(centroids_new(:,1))+0.5*(max(centroids_new(:,1))-min(centroids_new(:,1)))
centroid(2) = min(centroids_new(:,2))+0.5*(max(centroids_new(:,2))-min(centroids_new(:,2)))

% centroid(1) =  420.0;
% centroid(2) =  340.104;

plot(centroid(1), centroid(2), 'r+', 'MarkerSize', 10, 'LineWidth', 2); % 标记几何中心

% 4. 绘制扇形
num_sectors = 8;
angles = linspace(360, 0, num_sectors+1); % 计算每个扇形的起始和结束角度
radius = (max(max(centroid_all(:,1)) - min(centroid_all(:,1)), max(centroid_all(:,2)) - min(centroid_all(:,2)))/2);
% radius = 200;
for i = 1:num_sectors
    theta1 = deg2rad(angles(i));
    theta2 = deg2rad(angles(i+1));
    x1 = centroid(1) + radius*cos(theta1);
    y1 = centroid(2) + radius*sin(theta1);
    x2 = centroid(1) + radius*cos(theta2);
    y2 = centroid(2) + radius*sin(theta2);
    fill([centroid(1), x1, x2], [centroid(2), y1, y2], 'white', 'FaceAlpha', 0.1);
    text(centroid(1) + radius*0.8*cos((theta1 + theta2)/2), centroid(2) + radius*0.8*sin((theta1 + theta2)/2), num2str(i), 'HorizontalAlignment', 'center', 'Color', 'k');
end

% 5. 计算每个扇形内的能量强度
signal_strength = zeros(1, num_sectors);

for i = 1:num_sectors
    theta1 = deg2rad(angles(i));
    theta2 = deg2rad(angles(i+1));
    sector_mask = poly2mask([centroid(1), centroid(1) + radius*cos(theta1), centroid(1) + radius*cos(theta2)], ...
                     [centroid(2), centroid(2) + radius*sin(theta1), centroid(2) + radius*sin(theta2)], ...
                     ceil(max(centroids_new(:,2))), ceil(max(centroids_new(:,1))));
    sector_points = inpolygon(centroids_new(:,1), centroids_new(:,2), ...
                              [centroid(1), centroid(1) + radius*cos(theta1), centroid(1) + radius*cos(theta2)], ...
                              [centroid(2), centroid(2) + radius*sin(theta1), centroid(2) + radius*sin(theta2)]);
    if  isempty(energy_map(sector_points));
        signal_strength(i) = 0;
    else
    signal_strength(i) = mean(energy_map(sector_points));
    end

end

hold off;

% 6. 绘制信号强度图
figure%%fig3
plot(signal_strength,'LineWidth', 2, 'Color', 'r');
xlabel('Directions(rad)');
ylabel('Energy Intensity(a.u.)');
xticks(1:num_sectors);
set(gcf,'color','white')
colordef white;  

%% STEP2 分析共聚焦信号下的atp5a和Syn信号的分布
% 1. 导入atp5a图片
img1 = imread('C1-area2_roi.tif'); % 替换为你的图片文件名
img = im2uint8(mat2gray(img1));
figure%%fig4
imshow(img,'InitialMagnification', 400);
% imshow(img);
set(gcf,'color','white'); %窗口背景白色
colordef white; %2D/3D图背景黑色
colormap 'hot'
% 设置坐标轴范围，确保图像填充整个 figure
hold on;

% 2. 找到图片的几何中心
gray_img =  im2gray(img); % 转换为灰度图像
binary_img = imbinarize(gray_img); % 二值化处理

% 计算重心
stats = regionprops(binary_img);
[~, max_area_idx] = max([stats.Area]);  % 找到最大面积的索引
% 提取最大面积对象的中心点坐标
centroid = stats(max_area_idx).Centroid;
plot(centroid(1), centroid(2), 'r+', 'MarkerSize', 10, 'LineWidth', 2); % 标记几何中心

% 设置扇形的半径为图片宽度的一半
radius = size(img, 2) / 2;

% 3. 绘制12个扇形
num_sectors = 8;
angles = linspace(0, 360, num_sectors+1); % 计算每个扇形的起始和结束角度

% 绘制扇形
for i = 1:num_sectors
    theta1 = deg2rad(angles(i));
    theta2 = deg2rad(angles(i+1));
    x1 = centroid(1) + radius*cos(theta1);
    y1 = centroid(2) + radius*sin(theta1);
    x2 = centroid(1) + radius*cos(theta2);
    y2 = centroid(2) + radius*sin(theta2);
    % 绘制扇形区域
    fill([centroid(1), x1, x2], [centroid(2), y1, y2], 'white', 'FaceAlpha', 0.1,'EdgeColor', 'black');
    text(centroid(1) + radius*0.7*cos((theta1 + theta2)/2), centroid(2) + radius*0.7*sin((theta1 + theta2)/2), num2str(i), 'HorizontalAlignment', 'center', 'Color','k');
end

% 4. 测量每个扇形内的信号强度
signal_strength_atp5a = zeros(1, num_sectors);

for i = 1:num_sectors
    theta1 = deg2rad(angles(i));
    theta2 = deg2rad(angles(i+1));
    mask = poly2mask([centroid(1), centroid(1) + radius*cos(theta1), centroid(1) + radius*cos(theta2)], ...
                     [centroid(2), centroid(2) + radius*sin(theta1), centroid(2) + radius*sin(theta2)], ...
                     size(gray_img, 1), size(gray_img, 2));
    sector_pixels = gray_img(mask);
    signal_strength_atp5a(i) = mean(sector_pixels);
end

hold off;

% 1. 导入syn图片
figure%%fig5
img4 = imread('C2-area2_roi.tif'); % 替换为你的图片文件名
img2 = im2uint8(mat2gray(img4));
imshow(img2,'InitialMagnification', 400);
colormap 'hot'
set(gcf,'color','white'); %窗口背景白色
colordef white; %2D/3D图背景黑色
hold on;
 % 设置坐标轴范围，确保图像填充整个 figure
axis([0.5 size(img2, 2)+0.5 0.5 size(img2, 1)+0.5]);
gray_img2 =  im2gray(img2); % 转换为灰度图像
% 设置扇形的半径为图片宽度的一半
radius2 = (size(img, 2) / 2)*1.5;
% 绘制扇形
for i = 1:num_sectors
    theta1 = deg2rad(angles(i));
    theta2 = deg2rad(angles(i+1));
    x1 = centroid(1) + radius2*cos(theta1);
    y1 = centroid(2) + radius2*sin(theta1);
    x2 = centroid(1) + radius2*cos(theta2);
    y2 = centroid(2) + radius2*sin(theta2);
    % 绘制扇形区域
    fill([centroid(1), x1, x2], [centroid(2), y1, y2], 'white', 'FaceAlpha', 0.1,'EdgeColor', 'white');
    % 添加方位标签
    text(centroid(1) + radius2*0.3*cos((theta1 + theta2)/2), centroid(2) + radius2*0.3*sin((theta1 + theta2)/2), num2str(i), 'HorizontalAlignment', 'center', 'Color', 'w');
end
% 4. 测量每个扇形内的信号强度
signal_strength_syn = zeros(1, num_sectors);

for i = 1:num_sectors
    theta1 = deg2rad(angles(i));
    theta2 = deg2rad(angles(i+1));
    mask2 = poly2mask([centroid(1), centroid(1) + radius2*cos(theta1), centroid(1) + radius2*cos(theta2)], ...
                     [centroid(2), centroid(2) + radius2*sin(theta1), centroid(2) + radius2*sin(theta2)], ...
                     size(gray_img2, 1), size(gray_img2, 2));
    sector_pixels = gray_img2(mask2);
    signal_strength_syn(i) = max(sector_pixels);
end
% 
hold off;
figure%%fig6
subplot(2,1,1)
plot(signal_strength_syn,'LineWidth', 2, 'Color', 'g')
xlabel('Directions(rad)');
ylabel('Intensity(a.u.)');
axis tight
subplot(2,1,2)
plot(signal_strength,'LineWidth', 2, 'Color', 'r');
xlabel('Directions(rad)');
ylabel('Energy Intensity(a.u.)');
xticks(1:num_sectors);

set(gcf,'color','white'); %窗口背景白色
colordef white; %2D/3D图背景黑色
axis tight
grid on


%% STEP 3 计算MINFLUX atp5a 密度 共聚焦atp5a的信号强度与syn信号的相关性

% 计算相关系数矩阵和p值矩阵
[R, P] = corrcoef(signal_strength, signal_strength_syn);

% 提取相关系数和p值
r_value_m = R(1, 2);
p_value_m = P(1, 2);

% 执行线性拟合（交换X和Y轴）
coefficients = polyfit(signal_strength_syn, signal_strength, 1); % 交换了X和Y输入顺序

% 提取斜率和截距
slope = coefficients(1);
intercept = coefficients(2);

% 显示线性回归方程
disp(['线性回归方程: y = ', num2str(slope), 'x + ', num2str(intercept)]);

% 绘制散点图（交换X和Y坐标）
figure;
scatter(signal_strength_syn, signal_strength); % 交换了X和Y坐标
hold on;

% 生成新的x轴范围（基于原Y数据）
x_values = linspace(min(signal_strength_syn), max(signal_strength_syn), 100);
y_values = slope * x_values + intercept;

% 绘制回归线（注意保持X-Y对应关系）
plot(x_values, y_values, 'r--', 'LineWidth', 2);

% 调整坐标轴标签
xlabel('Signal Strength (Syn)');  % 原Y轴标签现在作为X轴
ylabel('Signal Strength (atp5a MINFLUX)');  % 原X轴标签现在作为Y轴
title('Linear Regression');
set(gcf,'color','white');
colordef white;

%计算atp5a共聚焦和Syn共聚焦信号的相关性

% 计算相关系数矩阵和p值矩阵
[R, P] = corrcoef(signal_strength_atp5a, signal_strength_syn);
% 提取相关系数和p值
r_value_c = R(1, 2);
p_value_c = P(1, 2);
% 执行线性拟合
coefficients = polyfit(signal_strength_atp5a, signal_strength_syn, 1); % 这里的1表示进行线性拟合
% 提取斜率和截距
slope = coefficients(1);
intercept = coefficients(2);
% 显示线性回归方程
disp(['线性回归方程: y = ', num2str(slope), 'x + ', num2str(intercept)]);
% 绘制散点图
figure%% fig.8
scatter(signal_strength_atp5a, signal_strength_syn);
hold on;
% 绘制线性回归线
x_values = linspace(min(signal_strength_atp5a), max(signal_strength_atp5a), 100); % 在 x 范围内生成 100 个均匀间隔的点
y_values = slope * x_values + intercept; % 根据线性回归方程计算对应的 y 值
plot(x_values, y_values, 'r--', 'LineWidth', 2); % 绘制红色虚线，代表线性回归线
% 添加标签和标题
xlabel('Signal Strength (atp5a)');
ylabel('Signal Strength (Syn)');
title('Linear Regression');
set(gcf,'color','white'); %窗口背景白色
colordef white; %2D/3D图背景黑色

%% 计算tuning index
% high_syn_mask=find(signal_strength_syn>mean(signal_strength_syn))
% low_syn_mask=find(signal_strength_syn<mean(signal_strength_syn))
% high_syn_energy=mean(signal_strength(high_syn_mask));
% low_syn_energy=mean(signal_strength(low_syn_mask));

max_value = max(signal_strength_syn); % 找到最大值
high_syn_mask = find(signal_strength_syn == max_value); 
high_syn_energy=signal_strength(high_syn_mask);
min_value = min(signal_strength_syn); % 找到最大值
low_syn_mask = find(signal_strength_syn == min_value); 
low_syn_energy=signal_strength(low_syn_mask);


%方向选择性指数（Direction Selectivity Index，DSI）
area2_DSI_energy=(high_syn_energy-low_syn_energy)/(high_syn_energy+low_syn_energy);
 

%随机计算

num_shuffles = 1000;
% 存储每次打乱后的DSI值
shuffled_area2_DSI_energy = zeros(1, num_shuffles);
% 进行1000次随机打乱
for i = 1:num_shuffles
    % 随机打乱signal_strength_syn数据
    shuffled_signal_strength_syn = signal_strength_syn(randperm(length(signal_strength_syn)));
    
    % 计算打乱后的高和低syn_mask
     high_syn_mask = find(shuffled_signal_strength_syn > mean(shuffled_signal_strength_syn));
     low_syn_mask = find(shuffled_signal_strength_syn < mean(shuffled_signal_strength_syn));
     % max_value = max(shuffled_signal_strength_syn); % 找到最大值
     % high_syn_mask = find(shuffled_signal_strength_syn == max_value); 
     % min_value = min(shuffled_signal_strength_syn); % 找到最大值
     % low_syn_mask = find(shuffled_signal_strength_syn == min_value); 
    % 计算高和低syn_mask的能量均值

high_syn_energy_shuffeled=mean(signal_strength(high_syn_mask));

low_syn_energy_shuffeled=mean(signal_strength(low_syn_mask));
    
    % 计算方向选择性指数DSI
 
    % shuffled_area2_DSI_energy(i) = (high_syn_energy - low_syn_energy) / (high_syn_energy + low_syn_energy);
end

% 计算shuffled_area2_DSI_energy的均值
% mean_shuffled_area2_DSI_energy = mean(shuffled_area2_DSI_energy);
% p_value = mean(shuffled_area2_DSI_energy >=area2_DSI_energy);
%% 数据的储存！！

save area2_distibution_analysis.mat r_value_c r_value_m p_value_m p_value_c signal_strength signal_strength_syn signal_strength_atp5a area2_DSI_energy  xlim ylim zlim high_syn_energy low_syn_energy high_syn_energy_shuffeled low_syn_energy_shuffeled  