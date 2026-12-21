# dk cortical atlas produces stable mesh layout

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
                 name n_vertices n_faces x_min x_max  y_min y_max z_min z_max
        left inflated      15444   25614   -83   0.0 -108.0 108.0 -72.9  73.0
       right inflated      15446   25616     0  81.8 -107.7 107.7 -73.3  73.3
        color_mode n_colors colour_join opacity is_flatmap
       vertexcolor       36    78001f96       1      FALSE
       vertexcolor       36    78001f96       1      FALSE

# dk single hemisphere has medial edge at midline

    Code
      print(widget_summary(lh), row.names = FALSE)
    Output
                name n_vertices n_faces x_min x_max y_min y_max z_min z_max
       left inflated      15444   25614   -83     0  -108   108 -72.9    73
        color_mode n_colors colour_join opacity is_flatmap
       vertexcolor       36    78001f96       1      FALSE

---

    Code
      print(widget_summary(rh), row.names = FALSE)
    Output
                 name n_vertices n_faces x_min x_max  y_min y_max z_min z_max
       right inflated      15446   25616     0  81.8 -107.7 107.7 -73.3  73.3
        color_mode n_colors colour_join opacity is_flatmap
       vertexcolor       36    78001f96       1      FALSE

# dk pial surface produces stable mesh layout

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
             name n_vertices n_faces x_min x_max  y_min y_max z_min z_max  color_mode
        left pial      15444   25614   -70     0 -104.7  68.9 -48.3  78.1 vertexcolor
       right pial      15446   25616     0    70 -104.4  69.2 -48.4  79.2 vertexcolor
       n_colors colour_join opacity is_flatmap
             36    78001f96       1      FALSE
             36    78001f96       1      FALSE

# aseg subcortical atlas produces stable mesh layout

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
                    name n_vertices n_faces x_min x_max y_min y_max z_min z_max
       cerebellum cortex      10618   21228 -52.9   1.0 -92.8 -33.1 -63.8  -2.3
                thalamus       1864    3724 -26.4  -0.4 -36.8  -2.2  -6.7  16.8
                 caudate       1512    3028 -21.3  -6.4 -23.0  24.4  -8.9  23.4
                 putamen       1998    3992 -36.4 -12.1 -21.8  17.7 -15.2  12.6
                pallidum        723    1442 -27.9 -12.0 -17.9   5.8  -8.8   4.7
              brain stem       4608    9212 -16.5  17.7 -49.6 -14.4 -70.5  -0.8
             hippocampus       1892    3780 -37.3 -12.4 -42.9  -7.2 -31.1   4.1
                amygdala        710    1416 -32.7 -14.3 -14.6  -1.1 -31.0 -10.9
          accumbens area        432     860 -14.9  -5.0   2.3  17.8 -15.0  -3.2
               ventraldc       1683    3366 -29.0   1.3 -30.8   0.5 -21.3  -2.5
                  vessel         77     150 -30.5 -24.9  -5.4  -0.5 -11.8  -9.2
          choroid plexus        877    1770 -35.5   0.5 -39.7  20.3 -13.6  18.7
       cerebellum cortex      10823   21650  -0.5  54.1 -92.9 -33.1 -64.0  -2.2
                thalamus       1853    3702   1.0  25.7 -36.6  -1.2  -5.6  17.2
                 caudate       1620    3244   6.5  22.2 -22.6  23.8  -7.7  24.7
                 putamen       1935    3866  12.8  36.4 -20.7  18.0 -15.1  12.7
                pallidum        688    1372  13.8  28.9 -17.4   5.5  -8.0   5.1
             hippocampus       1877    3750  14.3  38.9 -42.7  -7.5 -30.9   4.9
                amygdala        730    1456  15.5  33.9 -13.9  -0.5 -31.4 -10.8
          accumbens area        420     836   5.6  15.5   1.3  18.8 -14.2  -4.2
               ventraldc       1683    3366   1.6  30.9 -30.6   0.8 -20.8  -1.2
                  vessel         71     138  28.3  32.4  -4.8   0.4 -11.7  -9.6
          choroid plexus       1194    2352  -0.2  38.0 -39.4  19.9 -14.2  21.0
            optic chiasm        170     348  -6.2   6.2  -2.4   2.5 -21.6 -15.9
            cc posterior        518    1032  -2.5   2.8 -44.7 -26.3   6.8  26.0
        cc mid posterior        314     620  -2.4   2.4 -26.8 -10.8  18.6  29.2
              cc central        267     530  -2.4   2.4 -10.6   4.9  21.4  29.6
         cc mid anterior        305     606  -2.4   2.4   4.4  19.8  13.1  26.2
             cc anterior        504    1004  -2.5   3.0  15.3  32.9  -3.3  17.0
       color_mode n_colors colour_join opacity is_flatmap
        facecolor        1    76f1b6ce       1      FALSE
        facecolor        1    05f59523       1      FALSE
        facecolor        1    f061984b       1      FALSE
        facecolor        1    009f441e       1      FALSE
        facecolor        1    1ba6b055       1      FALSE
        facecolor        1    88f4f0b6       1      FALSE
        facecolor        1    3c776ce0       1      FALSE
        facecolor        1    efcf60a2       1      FALSE
        facecolor        1    2bdf3f88       1      FALSE
        facecolor        1    8c5ea8f1       1      FALSE
        facecolor        1    ca9e2bc9       1      FALSE
        facecolor        1    f093d8b6       1      FALSE
        facecolor        1    76f1b6ce       1      FALSE
        facecolor        1    05f59523       1      FALSE
        facecolor        1    f061984b       1      FALSE
        facecolor        1    009f441e       1      FALSE
        facecolor        1    b3e9c6c1       1      FALSE
        facecolor        1    3c776ce0       1      FALSE
        facecolor        1    efcf60a2       1      FALSE
        facecolor        1    2bdf3f88       1      FALSE
        facecolor        1    8c5ea8f1       1      FALSE
        facecolor        1    ca9e2bc9       1      FALSE
        facecolor        1    de08cd34       1      FALSE
        facecolor        1    3c89dd8f       1      FALSE
        facecolor        1    62bc78ae       1      FALSE
        facecolor        1    90f4a7fb       1      FALSE
        facecolor        1    d0963e7d       1      FALSE
        facecolor        1    892ab818       1      FALSE
        facecolor        1    ad29bad5       1      FALSE

# cerebellar atlas produces stable mesh layout

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
             name n_vertices n_faces x_min x_max y_min y_max z_min z_max  color_mode
       cerebellum      39449   66927 -53.6  56.0 -91.7   0.0 -64.6   0.0 vertexcolor
          Dentate        735    1466 -21.1  -6.7 -68.9 -49.0 -42.5 -26.0   facecolor
          Dentate        794    1584   7.2  22.2 -69.1 -48.3 -43.5 -25.8   facecolor
       Interposed        162     320  -8.9  -4.1 -62.3 -53.4 -33.1 -24.9   facecolor
       Interposed        174     344   5.1  10.6 -61.9 -53.2 -33.5 -24.8   facecolor
        Fastigial         11      18  -1.4  -1.2 -54.8 -54.6 -27.4 -27.2   facecolor
        Fastigial         12      20   2.3   2.5 -54.7 -54.5 -27.4 -27.1   facecolor
       n_colors colour_join opacity is_flatmap
             21    1c88cc6e     0.3      FALSE
              1    35783805     1.0      FALSE
              1    35783805     1.0      FALSE
              1    c9b3429e     1.0      FALSE
              1    c9b3429e     1.0      FALSE
              1    dc4363e7     1.0      FALSE
              1    dc4363e7     1.0      FALSE

# cortical + glassbrain composes as expected

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
                    name n_vertices n_faces x_min x_max  y_min y_max z_min z_max
        glass brain left      10242   20480   -83   0.0 -108.0 108.0 -72.9  73.0
       glass brain right      10242   20480     0  81.8 -107.7 107.7 -73.3  73.3
           left inflated      15444   25614   -83   0.0 -108.0 108.0 -72.9  73.0
          right inflated      15446   25616     0  81.8 -107.7 107.7 -73.3  73.3
        color_mode n_colors colour_join opacity is_flatmap
       vertexcolor        1    871fe47e     0.2      FALSE
       vertexcolor        1    74fd20d1     0.2      FALSE
       vertexcolor       36    78001f96     1.0      FALSE
       vertexcolor       36    78001f96     1.0      FALSE

# aseg + glassbrain composes as expected

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
                    name n_vertices n_faces x_min x_max  y_min y_max z_min z_max
        glass brain left      10242   20480 -66.7   0.0 -102.7  66.0 -44.2  76.2
       glass brain right      10242   20480   0.0  65.7 -102.5  65.8 -44.5  76.5
       cerebellum cortex      10618   21228 -52.9   1.0  -92.8 -33.1 -63.8  -2.3
                thalamus       1864    3724 -26.4  -0.4  -36.8  -2.2  -6.7  16.8
                 caudate       1512    3028 -21.3  -6.4  -23.0  24.4  -8.9  23.4
                 putamen       1998    3992 -36.4 -12.1  -21.8  17.7 -15.2  12.6
                pallidum        723    1442 -27.9 -12.0  -17.9   5.8  -8.8   4.7
              brain stem       4608    9212 -16.5  17.7  -49.6 -14.4 -70.5  -0.8
             hippocampus       1892    3780 -37.3 -12.4  -42.9  -7.2 -31.1   4.1
                amygdala        710    1416 -32.7 -14.3  -14.6  -1.1 -31.0 -10.9
          accumbens area        432     860 -14.9  -5.0    2.3  17.8 -15.0  -3.2
               ventraldc       1683    3366 -29.0   1.3  -30.8   0.5 -21.3  -2.5
                  vessel         77     150 -30.5 -24.9   -5.4  -0.5 -11.8  -9.2
          choroid plexus        877    1770 -35.5   0.5  -39.7  20.3 -13.6  18.7
       cerebellum cortex      10823   21650  -0.5  54.1  -92.9 -33.1 -64.0  -2.2
                thalamus       1853    3702   1.0  25.7  -36.6  -1.2  -5.6  17.2
                 caudate       1620    3244   6.5  22.2  -22.6  23.8  -7.7  24.7
                 putamen       1935    3866  12.8  36.4  -20.7  18.0 -15.1  12.7
                pallidum        688    1372  13.8  28.9  -17.4   5.5  -8.0   5.1
             hippocampus       1877    3750  14.3  38.9  -42.7  -7.5 -30.9   4.9
                amygdala        730    1456  15.5  33.9  -13.9  -0.5 -31.4 -10.8
          accumbens area        420     836   5.6  15.5    1.3  18.8 -14.2  -4.2
               ventraldc       1683    3366   1.6  30.9  -30.6   0.8 -20.8  -1.2
                  vessel         71     138  28.3  32.4   -4.8   0.4 -11.7  -9.6
          choroid plexus       1194    2352  -0.2  38.0  -39.4  19.9 -14.2  21.0
            optic chiasm        170     348  -6.2   6.2   -2.4   2.5 -21.6 -15.9
            cc posterior        518    1032  -2.5   2.8  -44.7 -26.3   6.8  26.0
        cc mid posterior        314     620  -2.4   2.4  -26.8 -10.8  18.6  29.2
              cc central        267     530  -2.4   2.4  -10.6   4.9  21.4  29.6
         cc mid anterior        305     606  -2.4   2.4    4.4  19.8  13.1  26.2
             cc anterior        504    1004  -2.5   3.0   15.3  32.9  -3.3  17.0
        color_mode n_colors colour_join opacity is_flatmap
       vertexcolor        1    871fe47e    0.15      FALSE
       vertexcolor        1    74fd20d1    0.15      FALSE
         facecolor        1    76f1b6ce    1.00      FALSE
         facecolor        1    05f59523    1.00      FALSE
         facecolor        1    f061984b    1.00      FALSE
         facecolor        1    009f441e    1.00      FALSE
         facecolor        1    1ba6b055    1.00      FALSE
         facecolor        1    88f4f0b6    1.00      FALSE
         facecolor        1    3c776ce0    1.00      FALSE
         facecolor        1    efcf60a2    1.00      FALSE
         facecolor        1    2bdf3f88    1.00      FALSE
         facecolor        1    8c5ea8f1    1.00      FALSE
         facecolor        1    ca9e2bc9    1.00      FALSE
         facecolor        1    f093d8b6    1.00      FALSE
         facecolor        1    76f1b6ce    1.00      FALSE
         facecolor        1    05f59523    1.00      FALSE
         facecolor        1    f061984b    1.00      FALSE
         facecolor        1    009f441e    1.00      FALSE
         facecolor        1    b3e9c6c1    1.00      FALSE
         facecolor        1    3c776ce0    1.00      FALSE
         facecolor        1    efcf60a2    1.00      FALSE
         facecolor        1    2bdf3f88    1.00      FALSE
         facecolor        1    8c5ea8f1    1.00      FALSE
         facecolor        1    ca9e2bc9    1.00      FALSE
         facecolor        1    de08cd34    1.00      FALSE
         facecolor        1    3c89dd8f    1.00      FALSE
         facecolor        1    62bc78ae    1.00      FALSE
         facecolor        1    90f4a7fb    1.00      FALSE
         facecolor        1    d0963e7d    1.00      FALSE
         facecolor        1    892ab818    1.00      FALSE
         facecolor        1    ad29bad5    1.00      FALSE

# cerebellar + glassbrain composes as expected

    Code
      print(widget_summary(p), row.names = FALSE)
    Output
                    name n_vertices n_faces x_min x_max  y_min y_max z_min z_max
        glass brain left      10242   20480 -66.7   0.0 -102.7  66.0 -44.2  76.2
       glass brain right      10242   20480   0.0  65.7 -102.5  65.8 -44.5  76.5
              cerebellum      39449   66927 -53.6  56.0  -91.7   0.0 -64.6   0.0
                 Dentate        735    1466 -21.1  -6.7  -68.9 -49.0 -42.5 -26.0
                 Dentate        794    1584   7.2  22.2  -69.1 -48.3 -43.5 -25.8
              Interposed        162     320  -8.9  -4.1  -62.3 -53.4 -33.1 -24.9
              Interposed        174     344   5.1  10.6  -61.9 -53.2 -33.5 -24.8
               Fastigial         11      18  -1.4  -1.2  -54.8 -54.6 -27.4 -27.2
               Fastigial         12      20   2.3   2.5  -54.7 -54.5 -27.4 -27.1
        color_mode n_colors colour_join opacity is_flatmap
       vertexcolor        1    871fe47e    0.15      FALSE
       vertexcolor        1    74fd20d1    0.15      FALSE
       vertexcolor       21    1c88cc6e    0.30      FALSE
         facecolor        1    35783805    1.00      FALSE
         facecolor        1    35783805    1.00      FALSE
         facecolor        1    c9b3429e    1.00      FALSE
         facecolor        1    c9b3429e    1.00      FALSE
         facecolor        1    dc4363e7    1.00      FALSE
         facecolor        1    dc4363e7    1.00      FALSE

