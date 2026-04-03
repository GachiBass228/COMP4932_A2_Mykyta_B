function jpeg_decoder()
    % Input Data
    dc_value = -26;
    rlc_pairs = [0, -3; 1, -3; 0, -2; 0, -6; 0, 2; 0, -4; 0, 1; ...
                 0, -3; 0, 1; 0, 1; 0, 5; 0, 1; 0, 2; 0, -1; 0, 2; ...
                 5, -1; 0, -1; 0, 0];

    % Standard JPEG Luminance Quantization Table
    Q = [16 11 10 16 24 40 51 61;
         12 12 14 19 26 58 60 55;
         14 13 16 24 40 57 69 56;
         14 17 22 29 51 87 80 62;
         18 22 37 56 68 109 103 77;
         24 35 55 64 81 104 113 92;
         49 64 78 87 103 121 120 101;
         72 92 95 98 112 100 103 99];

    % Step 1: Decode the 64-vector
    vector64 = dc_value;
    for i = 1:size(rlc_pairs, 1)
        run = rlc_pairs(i, 1);
        val = rlc_pairs(i, 2);
        
        if run == 0 && val == 0, break; end 
        
        if run > 0
            vector64 = [vector64, zeros(1, run)];
        end
        vector64 = [vector64, val];
    end

    vector64(end+1:64) = 0;

    % Step 2: Reconstruct 8x8 block using Zig-Zag scan
    zigzag_map = [
        1,  2,  6,  7, 15, 16, 28, 29;
        3,  5,  8, 14, 17, 27, 30, 43;
        4,  9, 13, 18, 26, 31, 42, 44;
       10, 12, 19, 25, 32, 41, 45, 54;
       11, 20, 24, 33, 40, 46, 53, 55;
       21, 23, 34, 39, 47, 52, 56, 61;
       22, 35, 38, 48, 51, 57, 60, 62;
       36, 37, 49, 50, 58, 59, 63, 64];

    F_quantized = zeros(8, 8);
    for k = 1:64
        [r, c] = find(zigzag_map == k);
        F_quantized(r, c) = vector64(k);
    end

    % Step 3: Dequantization
    F = F_quantized .* Q;

    % Step 4: 2D IDCT
    f_tilde = zeros(8, 8);
    C = @(xi) (xi == 0) * (sqrt(2)/2) + (xi > 0) * 1;

    for i = 0:7
        for j = 0:7
            sum_val = 0;
            for u = 0:7
                for v = 0:7
                    cos_u = cos(((2*i + 1) * u * pi) / 16);
                    cos_v = cos(((2*j + 1) * v * pi) / 16);
                    sum_val = sum_val + (C(u) * C(v) / 4) * F(u+1, v+1) * cos_u * cos_v;
                end
            end
            f_tilde(i+1, j+1) = sum_val;
        end
    end

    fprintf('Step 4 Checkpoint Matrix (f_tilde):\n');
    disp(round(f_tilde));

    % Step 5: Add 128 
    final_pixels = round(f_tilde) + 128;
    
    final_pixels = max(0, min(255, final_pixels));

    fprintf('\nStep 5 Final Pixel Values (0-255):\n');
    disp(uint8(final_pixels));
    imshow(uint8(final_pixels));
    colormap gray;
end
