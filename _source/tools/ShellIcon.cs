using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class ShellIcon
{
    [ComImport, Guid("bcc18b79-ba16-442f-80c4-8a59c30c463b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IShellItemImageFactory { void GetImage(SIZE size, int flags, out IntPtr phbm); }

    [StructLayout(LayoutKind.Sequential)]
    struct SIZE { public int cx, cy; public SIZE(int x, int y) { cx = x; cy = y; } }

    [DllImport("shell32.dll", CharSet = CharSet.Unicode, PreserveSig = false)]
    static extern void SHCreateItemFromParsingName(string path, IntPtr pbc, [MarshalAs(UnmanagedType.LPStruct)] Guid riid, out IShellItemImageFactory ppv);

    [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr h);

    // Saves the file's shell icon at the given size as a PNG with alpha (SIIGBF_ICONONLY = 4)
    public static void Save(string file, string png, int size)
    {
        IShellItemImageFactory f;
        SHCreateItemFromParsingName(file, IntPtr.Zero, typeof(IShellItemImageFactory).GUID, out f);
        IntPtr hbm;
        f.GetImage(new SIZE(size, size), 4, out hbm);
        try
        {
            using (var src = Image.FromHbitmap(hbm))
            {
                var bmp = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb);
                var rect = new Rectangle(0, 0, src.Width, src.Height);
                var sd = ((Bitmap)src).LockBits(rect, ImageLockMode.ReadOnly, PixelFormat.Format32bppRgb);
                var dd = bmp.LockBits(rect, ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
                var row = new byte[src.Width * 4];
                for (int y = 0; y < src.Height; y++)
                {
                    Marshal.Copy(new IntPtr(sd.Scan0.ToInt64() + (long)y * sd.Stride), row, 0, row.Length);
                    Marshal.Copy(row, 0, new IntPtr(dd.Scan0.ToInt64() + (long)y * dd.Stride), row.Length);
                }
                ((Bitmap)src).UnlockBits(sd); bmp.UnlockBits(dd);
                bmp.Save(png, ImageFormat.Png);
                bmp.Dispose();
            }
        }
        finally { DeleteObject(hbm); }
    }
}
