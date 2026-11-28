using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;

public static class GifResize
{
    // Scales an animated GIF, keeping every `step`-th frame (delays are summed), and re-encodes it.
    public static string Run(string src, string dst, double scale, int step)
    {
        using (var img = Image.FromFile(src))
        {
            var fd = new FrameDimension(img.FrameDimensionsList[0]);
            int n = img.GetFrameCount(fd);
            int[] delays = new int[n];
            try
            {
                var pi = img.GetPropertyItem(0x5100);
                for (int i = 0; i < n; i++) delays[i] = BitConverter.ToInt32(pi.Value, i * 4);
            }
            catch { for (int i = 0; i < n; i++) delays[i] = 4; }

            int W = Math.Max(1, (int)Math.Round(img.Width * scale));
            int H = Math.Max(1, (int)Math.Round(img.Height * scale));

            using (var fs = new FileStream(dst, FileMode.Create))
            using (var bw = new BinaryWriter(fs))
            {
                bw.Write(new byte[] { (byte)'G', (byte)'I', (byte)'F', (byte)'8', (byte)'9', (byte)'a' });
                bw.Write((ushort)W); bw.Write((ushort)H);
                bw.Write((byte)0); bw.Write((byte)0); bw.Write((byte)0);
                // NETSCAPE2.0 infinite loop
                bw.Write(new byte[] { 0x21, 0xFF, 0x0B });
                bw.Write(System.Text.Encoding.ASCII.GetBytes("NETSCAPE2.0"));
                bw.Write(new byte[] { 0x03, 0x01, 0x00, 0x00, 0x00 });

                int written = 0;
                for (int i = 0; i < n; i += step)
                {
                    int delay = 0;
                    for (int k = i; k < Math.Min(n, i + step); k++) delay += delays[k];
                    if (delay < 2) delay = 2;

                    img.SelectActiveFrame(fd, i);
                    Color[] srcPal = img.Palette.Entries;

                    using (var bmp = new Bitmap(W, H, PixelFormat.Format32bppArgb))
                    {
                        using (var g = Graphics.FromImage(bmp))
                        {
                            g.Clear(Color.Transparent);
                            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                            g.CompositingMode = CompositingMode.SourceCopy;
                            using (var ia = new ImageAttributes())
                            {
                                ia.SetWrapMode(WrapMode.TileFlipXY);
                                g.DrawImage(img, new Rectangle(0, 0, W, H), 0, 0, img.Width, img.Height, GraphicsUnit.Pixel, ia);
                            }
                        }
                        byte[] px = GetPixels(bmp);
                        byte[] palette;
                        byte[] indices = Quantize(px, W, H, srcPal, out palette);

                        // Graphics control extension: restore to background, transparent index 0
                        bw.Write(new byte[] { 0x21, 0xF9, 0x04, (2 << 2) | 1 });
                        bw.Write((ushort)delay);
                        bw.Write((byte)0); bw.Write((byte)0);
                        // Image descriptor with 256-entry local color table
                        bw.Write((byte)0x2C);
                        bw.Write((ushort)0); bw.Write((ushort)0);
                        bw.Write((ushort)W); bw.Write((ushort)H);
                        bw.Write((byte)(0x80 | 7));
                        bw.Write(palette);
                        Lzw(bw, indices);
                        written++;
                    }
                }
                bw.Write((byte)0x3B);
                return string.Format("{0}x{1}, {2} frames", W, H, written);
            }
        }
    }

    static byte[] GetPixels(Bitmap bmp)
    {
        var data = bmp.LockBits(new Rectangle(0, 0, bmp.Width, bmp.Height), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
        byte[] buf = new byte[bmp.Width * bmp.Height * 4];
        for (int y = 0; y < bmp.Height; y++)
            Marshal.Copy(data.Scan0 + y * data.Stride, buf, y * bmp.Width * 4, bmp.Width * 4);
        bmp.UnlockBits(data);
        return buf;
    }

    // Index 0 = transparent; 1..255 = opaque colors from the source frame palette
    // (or, if that palette is tiny, the most common colors of the frame).
    static byte[] Quantize(byte[] px, int W, int H, Color[] srcPal, out byte[] palette)
    {
        var colors = new List<int>();
        foreach (var c in srcPal)
        {
            if (c.A < 128) continue;
            int rgb = (c.R << 16) | (c.G << 8) | c.B;
            if (!colors.Contains(rgb)) colors.Add(rgb);
            if (colors.Count == 255) break;
        }
        if (colors.Count < 16)
        {
            var counts = new Dictionary<int, int>();
            for (int i = 0; i < px.Length; i += 4)
            {
                if (px[i + 3] < 128) continue;
                int key = ((px[i + 2] & 0xF8) << 16) | ((px[i + 1] & 0xF8) << 8) | (px[i] & 0xF8);
                int v; counts.TryGetValue(key, out v); counts[key] = v + 1;
            }
            var list = new List<KeyValuePair<int, int>>(counts);
            list.Sort((a, b) => b.Value.CompareTo(a.Value));
            colors.Clear();
            for (int i = 0; i < list.Count && i < 255; i++) colors.Add(list[i].Key | 0x040404);
        }

        palette = new byte[256 * 3];
        for (int i = 0; i < colors.Count; i++)
        {
            palette[(i + 1) * 3] = (byte)(colors[i] >> 16);
            palette[(i + 1) * 3 + 1] = (byte)(colors[i] >> 8);
            palette[(i + 1) * 3 + 2] = (byte)colors[i];
        }

        var cache = new Dictionary<int, byte>();
        byte[] idx = new byte[W * H];
        for (int p = 0, i = 0; p < idx.Length; p++, i += 4)
        {
            if (px[i + 3] < 128) { idx[p] = 0; continue; }
            int r = px[i + 2], g = px[i + 1], b = px[i];
            int key = (r << 16) | (g << 8) | b;
            byte best;
            if (!cache.TryGetValue(key, out best))
            {
                int bd = int.MaxValue;
                best = 1;
                for (int c = 0; c < colors.Count; c++)
                {
                    int dr = r - ((colors[c] >> 16) & 255), dg = g - ((colors[c] >> 8) & 255), db = b - (colors[c] & 255);
                    int d = dr * dr * 3 + dg * dg * 4 + db * db * 2;
                    if (d < bd) { bd = d; best = (byte)(c + 1); }
                }
                cache[key] = best;
            }
            idx[p] = best;
        }
        return idx;
    }

    static void Lzw(BinaryWriter bw, byte[] data)
    {
        const int minCode = 8;
        bw.Write((byte)minCode);
        int clear = 1 << minCode, eoi = clear + 1;
        var dict = new Dictionary<int, int>();
        int next = eoi + 1, size = minCode + 1;
        var outBytes = new List<byte>();
        int bitBuf = 0, bitCnt = 0;
        Action<int> emit = code =>
        {
            bitBuf |= code << bitCnt; bitCnt += size;
            while (bitCnt >= 8) { outBytes.Add((byte)(bitBuf & 255)); bitBuf >>= 8; bitCnt -= 8; }
        };
        emit(clear);
        int prefix = data[0];
        for (int i = 1; i < data.Length; i++)
        {
            int k = data[i];
            int key = (prefix << 8) | k;
            int code;
            if (dict.TryGetValue(key, out code)) { prefix = code; continue; }
            emit(prefix);
            if (next < 4096)
            {
                dict[key] = next++;
                if (next > (1 << size) && size < 12) size++;
            }
            else
            {
                emit(clear);
                dict.Clear(); next = eoi + 1; size = minCode + 1;
            }
            prefix = k;
        }
        emit(prefix);
        emit(eoi);
        if (bitCnt > 0) outBytes.Add((byte)(bitBuf & 255));
        for (int i = 0; i < outBytes.Count; i += 255)
        {
            int len = Math.Min(255, outBytes.Count - i);
            bw.Write((byte)len);
            bw.Write(outBytes.GetRange(i, len).ToArray());
        }
        bw.Write((byte)0);
    }
}
