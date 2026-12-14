$ErrorActionPreference = 'Stop'
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

public static class SymbolStickers
{
    private static readonly Color Ink = Color.FromArgb(38, 44, 39);
    private static readonly Color Paper = Color.FromArgb(255, 246, 215);

    public static void Make(string root)
    {
        Save(root, "number/zigzag-2.png", -9, g => Digit(g, "#ee795d",
            97, 96, 119, 68, 162, 65, 202, 85, 215, 121, 180, 162, 105, 233, 217, 238));
        Save(root, "number/crooked-4.png", 8, g => {
            Digit(g, "#77b982", 159, 71, 90, 172, 219, 180);
            Digit(g, "#77b982", 180, 111, 171, 244);
        });
        Save(root, "number/bent-5.png", -5, g => Digit(g, "#e8b654",
            217, 72, 116, 67, 99, 137, 157, 129, 206, 153, 222, 192, 194, 236, 143, 247, 97, 219));
        Save(root, "number/jagged-7.png", 10, g => Digit(g, "#9c95dc",
            86, 80, 128, 67, 217, 75, 185, 128, 160, 169, 143, 229, 116, 249));
        Save(root, "number/calculator/pocket-42.png", -12,
            g => Calculator(g, "#79b499", "42", false));
        Save(root, "number/calculator/desk-708.png", 9,
            g => Calculator(g, "#e59e70", "708", true));
        Save(root, "furniture/aooliances/number/microwave-45.png", -5, Microwave);
        Save(root, "furniture/aooliances/number/washer-38.png", 5, Washer);
        Save(root, "furniture/aooliances/number/rice-cooker-25.png", -7, RiceCooker);
        Save(root, "furniture/aooliances/number/air-conditioner-23.png", 5, AirConditioner);
        Save(root, "letter/crooked-a.png", -8, g => DrawGlyph(g, "#e47b64",
            new float[] { 87, 242, 140, 91, 159, 65, 183, 105, 230, 234 },
            new float[] { 110, 184, 163, 170, 206, 180 }));
        Save(root, "letter/jagged-k.png", 7, g => DrawGlyph(g, "#8eb97b",
            new float[] { 102, 67, 107, 148, 97, 244 },
            new float[] { 219, 78, 170, 114, 110, 156, 172, 184, 215, 239 }));
        Save(root, "letter/bent-m.png", -6, g => DrawGlyph(g, "#dcab56",
            new float[] { 75, 242, 83, 83, 108, 84, 163, 176, 210, 78, 233, 74, 244, 237 }));
        Save(root, "letter/zigzag-z.png", 9, g => DrawGlyph(g, "#9c95dc",
            new float[] { 86, 83, 146, 67, 229, 79, 184, 146, 153, 163, 97, 237, 163, 228, 230, 243 }));
        Save(root, "letter/keyboard/keyboard-asd.png", -8, Keyboard);
        Save(root, "letter/sign/exit-sign.png", 8, ExitSign);
        Save(root, "furniture/aooliances/letter/fridge-eco.png", -4, Fridge);
        Save(root, "tool/letter/x-scissors.png", -6, Scissors);
        Save(root, "animal/letter/s-snake.png", 5, Snake);
        Save(root, "monster/number/eight-eyed-monster.png", -5, EightMonster);
        Save(root, "sign/letter+number/b2-parking.png", 7, ParkingSign);
        Save(root, "tool/hammer.png", -13, Hammer);
        Save(root, "tool/wrench.png", 9, Wrench);
    }

    private static void Save(string root, string path, float angle, Action<Graphics> draw)
    {
        string destination = Path.Combine(root, path);
        Directory.CreateDirectory(Path.GetDirectoryName(destination));
        if (File.Exists(destination)) return;
        using (var bitmap = new Bitmap(320, 320, PixelFormat.Format32bppArgb))
        using (var graphics = Graphics.FromImage(bitmap))
        {
            graphics.Clear(Color.Transparent);
            graphics.SmoothingMode = SmoothingMode.AntiAlias;
            graphics.TranslateTransform(160, 160);
            graphics.RotateTransform(angle);
            graphics.TranslateTransform(-160, -160);
            draw(graphics);
            bitmap.Save(destination, ImageFormat.Png);
        }
    }

    private static Color Paint(string color) { return ColorTranslator.FromHtml(color); }

    private static PointF[] Points(float[] coords)
    {
        var points = new PointF[coords.Length / 2];
        for (int index = 0; index < points.Length; index++)
            points[index] = new PointF(coords[index * 2], coords[index * 2 + 1]);
        return points;
    }

    private static Pen Stroke(Color color, float width)
    {
        return new Pen(color, width) {
            LineJoin = LineJoin.Round, StartCap = LineCap.Round, EndCap = LineCap.Round
        };
    }

    private static void Digit(Graphics graphics, string fill, params float[] coords)
    {
        DrawGlyph(graphics, fill, coords);
    }

    private static void DrawGlyph(Graphics graphics, string fill, params float[][] strokes)
    {
        using (var rim = Stroke(Paper, 61))
        using (var outline = Stroke(Ink, 49))
        using (var color = Stroke(Paint(fill), 36))
        {
            var paths = Array.ConvertAll(strokes, Points);
            foreach (var path in paths) graphics.DrawLines(rim, path);
            foreach (var path in paths) graphics.DrawLines(outline, path);
            foreach (var path in paths) graphics.DrawLines(color, path);
        }
    }

    private static void Body(Graphics graphics, string fill, params float[] coords)
    {
        var points = Points(coords);
        using (var rim = Stroke(Paper, 21))
        using (var outline = Stroke(Ink, 8))
        using (var brush = new SolidBrush(Paint(fill)))
        {
            graphics.DrawPolygon(rim, points);
            graphics.FillPolygon(brush, points);
            graphics.DrawPolygon(outline, points);
        }
    }

    private static void Block(Graphics graphics, string fill, float left, float top, float width, float height)
    {
        using (var brush = new SolidBrush(Paint(fill)))
            graphics.FillRectangle(brush, left, top, width, height);
    }

    private static void Disc(Graphics graphics, string fill, float left, float top, float width, float height)
    {
        using (var brush = new SolidBrush(Paint(fill)))
            graphics.FillEllipse(brush, left, top, width, height);
    }

    private static void Line(Graphics graphics, string color, float width, params float[] coords)
    {
        using (var pen = Stroke(Paint(color), width))
            graphics.DrawLines(pen, Points(coords));
    }

    private static void Screen(Graphics graphics, string text, float left, float top, float width, float height)
    {
        Block(graphics, "#26352d", left, top, width, height);
        const string segments = "abcdef bc abdeg abcdg bcfg acdfg acdefg abc abcdefg abcdfg";
        var masks = segments.Split(' ');
        var paths = new float[][] {
            new float[] { 4, 0, 14, 0 }, new float[] { 17, 3, 17, 13 },
            new float[] { 17, 19, 17, 29 }, new float[] { 4, 32, 14, 32 },
            new float[] { 1, 19, 1, 29 }, new float[] { 1, 3, 1, 13 },
            new float[] { 4, 16, 14, 16 }
        };
        var saved = graphics.Save();
        float units = text.Length * 24 - 6;
        float scale = Math.Min((width - 9) / units, (height - 8) / 32);
        graphics.TranslateTransform(left + (width - units * scale) / 2, top + (height - 32 * scale) / 2);
        graphics.ScaleTransform(scale, scale);
        foreach (char character in text)
        {
            if (character == ':')
            {
                Disc(graphics, "#d2ff9f", 7, 8, 4, 4);
                Disc(graphics, "#d2ff9f", 7, 21, 4, 4);
            }
            else
            {
                foreach (char segment in masks[character - '0'])
                    Line(graphics, "#d2ff9f", 3, paths[segment - 'a']);
            }
            graphics.TranslateTransform(24, 0);
        }
        graphics.Restore(saved);
    }

    private static void Calculator(Graphics graphics, string fill, string text, bool wide)
    {
        float left = wide ? 61 : 86;
        float right = wide ? 257 : 233;
        float top = wide ? 69 : 46;
        Body(graphics, fill, left + 12, top + 4, right - 12, top, right, top + 15,
            right - 4, 250, right - 17, 269, left + 16, 266, left, 252, left + 2, top + 17);
        Screen(graphics, text, left + 17, top + 20, right - left - 34, 56);
        int columns = wide ? 4 : 3;
        for (int row = 0; row < 4; row++)
        {
            for (int column = 0; column < columns; column++)
            {
                float x = left + 20 + column * 40;
                float y = top + 87 + row * (wide ? 24 : 30);
                Block(graphics, "#3e4b3e", x, y + 3, 27, 18);
                Block(graphics, column == columns - 1 ? "#f4cb69" : "#f9edca", x, y, 27, 16);
                if (row == 0 && column < columns - 1)
                    Line(graphics, "#6e7965", 2, x + 9, y + 8, x + 18, y + 8);
            }
        }
    }

    private static void Microwave(Graphics graphics)
    {
        Body(graphics, "#e99b77", 39, 94, 274, 86, 288, 103, 280, 217,
            265, 228, 42, 222, 30, 209, 33, 108);
        Block(graphics, "#33443d", 48, 109, 151, 95);
        Block(graphics, "#58756e", 58, 119, 114, 73);
        Line(graphics, "#91a99a", 5, 70, 171, 108, 131, 127, 130);
        Line(graphics, "#faf0cb", 5, 185, 135, 185, 176);
        Screen(graphics, "45", 204, 111, 67, 48);
        Disc(graphics, "#5b4339", 221, 167, 35, 35);
        Disc(graphics, "#f9edca", 225, 170, 27, 27);
        Line(graphics, "#7a5245", 3, 239, 175, 241, 181);
    }

    private static void Washer(Graphics graphics)
    {
        Body(graphics, "#a3a8d2", 75, 46, 243, 51, 254, 67, 247, 250,
            234, 269, 76, 263, 65, 250, 65, 62);
        Line(graphics, "#645f89", 4, 72, 109, 247, 113);
        Block(graphics, "#e8dcec", 82, 72, 46, 22);
        Screen(graphics, "38", 165, 66, 71, 38);
        Disc(graphics, "#353548", 93, 127, 132, 120);
        Disc(graphics, "#d3ccde", 101, 134, 116, 106);
        Disc(graphics, "#527c85", 112, 144, 94, 86);
        Line(graphics, "#9bc4c0", 6, 125, 189, 142, 163, 171, 158);
        Line(graphics, "#e9e1ec", 6, 200, 180, 207, 183, 205, 198);
    }

    private static void RiceCooker(Graphics graphics)
    {
        Body(graphics, "#e6c37b", 55, 137, 65, 117, 112, 102, 119, 81, 195, 80,
            209, 104, 247, 115, 267, 144, 255, 215, 230, 238, 84, 238, 58, 216);
        Block(graphics, "#705747", 128, 90, 63, 12);
        Line(graphics, "#83614a", 5, 59, 144, 109, 156, 198, 156, 258, 143);
        Screen(graphics, "25", 115, 169, 90, 46);
        Disc(graphics, "#d57c57", 87, 186, 17, 17);
        Disc(graphics, "#859b67", 215, 185, 17, 17);
    }

    private static void AirConditioner(Graphics graphics)
    {
        Body(graphics, "#89b7ac", 43, 102, 276, 99, 289, 114, 279, 200,
            263, 220, 57, 212, 35, 194, 29, 121);
        Line(graphics, "#c7ded0", 6, 55, 123, 105, 119, 160, 120);
        Screen(graphics, "23", 194, 116, 64, 39);
        Line(graphics, "#3b5148", 13, 52, 174, 148, 179, 262, 176);
        Line(graphics, "#517567", 6, 60, 193, 155, 198, 252, 194);
        Disc(graphics, "#e6cb6b", 173, 132, 8, 8);
    }

    private static void Label(Graphics graphics, string text, float left, float top, float scale, string color)
    {
        var saved = graphics.Save();
        graphics.TranslateTransform(left, top);
        graphics.ScaleTransform(scale, scale);
        foreach (char letter in text)
        {
            const float width = 3.25f;
            switch (letter)
            {
                case 'A':
                    Line(graphics, color, width, 1, 20, 7, 0, 13, 20);
                    Line(graphics, color, width, 3, 13, 11, 13);
                    break;
                case 'B':
                    Line(graphics, color, width, 1, 0, 9, 0, 13, 3, 13, 7, 9, 10,
                        13, 13, 13, 17, 9, 20, 1, 20, 1, 0);
                    Line(graphics, color, width, 1, 10, 9, 10);
                    break;
                case 'C':
                    Line(graphics, color, width, 13, 1, 5, 0, 1, 4, 1, 16, 5, 20, 13, 19);
                    break;
                case 'D':
                    Line(graphics, color, width, 1, 0, 8, 0, 13, 4, 13, 16, 8, 20, 1, 20, 1, 0);
                    break;
                case 'E':
                    Line(graphics, color, width, 13, 0, 1, 0, 1, 20, 13, 20);
                    Line(graphics, color, width, 1, 10, 10, 10);
                    break;
                case 'I':
                    Line(graphics, color, width, 7, 0, 7, 20);
                    Line(graphics, color, width, 3, 0, 11, 0);
                    Line(graphics, color, width, 3, 20, 11, 20);
                    break;
                case 'O':
                    Line(graphics, color, width, 5, 0, 9, 0, 13, 4, 13, 16, 9, 20, 5, 20, 1, 16, 1, 4, 5, 0);
                    break;
                case 'S':
                    Line(graphics, color, width, 13, 1, 4, 0, 1, 4, 1, 7, 12, 13, 13, 16, 10, 20, 1, 19);
                    break;
                case 'T':
                    Line(graphics, color, width, 1, 0, 13, 0);
                    Line(graphics, color, width, 7, 0, 7, 20);
                    break;
                case 'X':
                    Line(graphics, color, width, 1, 0, 13, 20);
                    Line(graphics, color, width, 13, 0, 1, 20);
                    break;
                case '2':
                    Line(graphics, color, width, 1, 3, 4, 0, 10, 0, 13, 4, 12, 8, 1, 20, 13, 20);
                    break;
            }
            graphics.TranslateTransform(19, 0);
        }
        graphics.Restore(saved);
    }

    private static void Keyboard(Graphics graphics)
    {
        Body(graphics, "#9d9ac9", 49, 93, 267, 88, 286, 107, 292, 205, 273, 223, 39, 224, 29, 204, 38, 109);
        Block(graphics, "#4e4967", 51, 111, 222, 86);
        for (int column = 0; column < 8; column++)
            Block(graphics, "#efe4d1", 58 + column * 26, 116, 21, 13);
        for (int column = 0; column < 3; column++)
        {
            float left = 100 + column * 43;
            Block(graphics, "#d5c5e2", left + 2, 139, 36, 47);
            Block(graphics, "#f4d788", left, 135, 35, 45);
            Label(graphics, "ASD".Substring(column, 1), left + 7, 142, 1.5f, "#3b3346");
        }
        Block(graphics, "#dfd1eb", 59, 143, 30, 32);
        Block(graphics, "#dfd1eb", 234, 141, 31, 30);
        Block(graphics, "#efe4d1", 102, 189, 119, 8);
    }

    private static void ExitSign(Graphics graphics)
    {
        Body(graphics, "#629470", 38, 101, 220, 101, 225, 79, 290, 155, 228, 222, 223, 202, 34, 207, 24, 184, 27, 119);
        Line(graphics, "#9fcb87", 4, 40, 115, 227, 116);
        Label(graphics, "EXIT", 53, 125, 2.9f, "#fbefc7");
    }

    private static void Fridge(Graphics graphics)
    {
        Body(graphics, "#8bbcb2", 82, 42, 226, 43, 245, 58, 240, 256, 224, 272, 86, 269, 72, 252, 73, 56);
        Line(graphics, "#43645b", 5, 79, 126, 238, 131);
        Line(graphics, "#deebd7", 6, 93, 56, 147, 56);
        Line(graphics, "#3e5c54", 8, 220, 89, 220, 111);
        Line(graphics, "#3e5c54", 8, 218, 151, 218, 188);
        Block(graphics, "#2d5444", 93, 156, 95, 49);
        Label(graphics, "ECO", 104, 165, 1.42f, "#ecfac9");
    }

    private static void OvalGrip(Graphics graphics, string fill, float left, float top)
    {
        using (var rim = Stroke(Paper, 33))
        using (var outline = Stroke(Ink, 23))
        using (var color = Stroke(Paint(fill), 15))
        {
            graphics.DrawEllipse(rim, left, top, 57, 63);
            graphics.DrawEllipse(outline, left, top, 57, 63);
            graphics.DrawEllipse(color, left, top, 57, 63);
        }
    }

    private static void Scissors(Graphics graphics)
    {
        Body(graphics, "#aababa", 63, 54, 94, 69, 171, 145, 225, 205, 204, 225,
            153, 166, 83, 96);
        Body(graphics, "#c3cdbe", 257, 52, 241, 90, 173, 163, 112, 224, 91, 202,
            151, 140, 220, 72);
        Line(graphics, "#e8f0d3", 5, 251, 64, 207, 113, 185, 135);
        OvalGrip(graphics, "#dc8a68", 60, 190);
        OvalGrip(graphics, "#dc8a68", 203, 191);
        Disc(graphics, "#333d3a", 146, 139, 29, 29);
        Disc(graphics, "#ecd08e", 153, 146, 15, 15);
    }

    private static void Snake(Graphics graphics)
    {
        DrawGlyph(graphics, "#89b85d", new float[] {
            218, 77, 175, 69, 137, 79, 106, 105, 111, 135, 142, 154, 188, 166,
            216, 190, 205, 219, 172, 238, 129, 242, 92, 223
        });
        Disc(graphics, "#a7cf76", 195, 58, 44, 41);
        Disc(graphics, "#ffffe7", 218, 62, 15, 15);
        Disc(graphics, "#26382a", 226, 66, 7, 9);
        Line(graphics, "#344235", 3, 234, 83, 226, 86, 218, 85);
        Line(graphics, "#e47670", 5, 237, 86, 256, 88, 264, 82);
        Line(graphics, "#e47670", 4, 255, 88, 264, 94);
        Line(graphics, "#578052", 5, 129, 88, 138, 99);
        Line(graphics, "#578052", 5, 114, 132, 126, 124);
        Line(graphics, "#578052", 5, 178, 169, 174, 180);
        Line(graphics, "#578052", 5, 192, 223, 183, 214);
        Line(graphics, "#578052", 5, 129, 232, 133, 221);
    }

    private static void EightMonster(Graphics graphics)
    {
        Body(graphics, "#bd79a2", 111, 218, 133, 230, 115, 265, 84, 265, 91, 253, 107, 247);
        Body(graphics, "#bd79a2", 196, 225, 210, 217, 222, 248, 239, 251, 246, 265, 209, 264);
        DrawGlyph(graphics, "#bd79a2",
            new float[] { 160, 139, 126, 130, 110, 101, 121, 71, 155, 60, 188, 69, 206, 95, 195, 126, 160, 139 },
            new float[] { 160, 139, 202, 151, 219, 181, 202, 217, 164, 232, 122, 224, 99, 198, 104, 166, 129, 149, 160, 139 });
        Disc(graphics, "#f9edda", 139, 78, 37, 39);
        Disc(graphics, "#273129", 144, 88, 15, 20);
        Disc(graphics, "#f9edda", 136, 161, 48, 50);
        Disc(graphics, "#273129", 160, 175, 18, 24);
        Disc(graphics, "#f9edda", 163, 178, 6, 6);
        Line(graphics, "#674257", 4, 136, 130, 157, 123, 180, 130);
    }

    private static void ParkingSign(Graphics graphics)
    {
        Body(graphics, "#5b7479", 146, 188, 175, 188, 173, 276, 150, 277);
        Body(graphics, "#668fc7", 48, 70, 245, 66, 275, 98, 264, 203, 61, 208, 43, 184);
        Line(graphics, "#9ebada", 5, 60, 88, 228, 84);
        Body(graphics, "#9ebada", 241, 68, 275, 99, 241, 100);
        Label(graphics, "B2", 90, 105, 4.1f, "#fff2cc");
        Disc(graphics, "#425b76", 61, 102, 9, 9);
        Disc(graphics, "#425b76", 240, 173, 9, 9);
    }

    private static void Hammer(Graphics graphics)
    {
        Body(graphics, "#d99257", 133, 107, 170, 104, 184, 245,
            174, 268, 139, 265, 127, 250);
        Line(graphics, "#f2b47b", 5, 142, 161, 143, 214, 149, 240);
        Body(graphics, "#949fa5", 58, 71, 87, 63, 107, 76, 199, 72, 230, 82,
            259, 118, 231, 110, 207, 104, 175, 115, 96, 112, 59, 120);
        Line(graphics, "#d5ded5", 6, 115, 88, 174, 84, 201, 86);
    }

    private static void Wrench(Graphics graphics)
    {
        Body(graphics, "#89aba0", 100, 59, 131, 45, 130, 73, 157, 97, 187, 76, 185, 49,
            214, 66, 226, 98, 212, 124, 183, 139, 173, 244, 160, 267,
            135, 270, 116, 249, 129, 137, 104, 123, 89, 93);
        Line(graphics, "#c9ddd1", 6, 151, 143, 144, 208);
        Disc(graphics, "#46675e", 130, 234, 31, 23);
    }
}
'@

[SymbolStickers]::Make((Join-Path $PSScriptRoot '2'))
