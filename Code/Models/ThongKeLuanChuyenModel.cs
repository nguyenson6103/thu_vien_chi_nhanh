using System;

namespace WebApp.Models
{
    /// <summary>
    /// Mot cap chi nhanh kem so lan luan chuyen va thoi gian trung binh.
    /// </summary>
    public class ThongKeLuanChuyenModel
    {
        public string TuMaSo { get; set; }
        public string TuTen { get; set; }
        public string DenMaSo { get; set; }
        public string DenTen { get; set; }
        public int SoLan { get; set; }
        public int SoHoanTat { get; set; }
        public int SoDangChay { get; set; }
        public int SoNgayTrungBinh { get; set; }
    }
}
