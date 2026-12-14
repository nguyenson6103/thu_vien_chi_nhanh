using System;
using System.Security.Cryptography;
using System.Text;

namespace WebApp.Helpers
{
    /// <summary>
    /// Bam mat khau bang SHA-256 KEM SALT ngau nhien.
    /// Tuyet doi khong dung MD5, cung khong dung SHA-256 tran (khong salt).
    /// </summary>
    public static class SecurityHelper
    {
        /// <summary>Sinh salt ngau nhien 16 byte, luu vao cot PasswordSalt.</summary>
        public static string GenerateSalt()
        {
            byte[] bytes = new byte[16];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(bytes);
            }
            return Convert.ToBase64String(bytes);
        }

        /// <summary>Bam mat khau voi salt. Ket qua 64 ky tu hex, luu vao cot PasswordHash.</summary>
        public static string HashPassword(string password, string salt)
        {
            using (SHA256 sha = SHA256.Create())
            {
                string combined = (salt ?? string.Empty) + (password ?? string.Empty);
                byte[] hash = sha.ComputeHash(Encoding.UTF8.GetBytes(combined));

                StringBuilder sb = new StringBuilder(hash.Length * 2);
                foreach (byte b in hash)
                {
                    sb.Append(b.ToString("x2"));
                }
                return sb.ToString();
            }
        }

        /// <summary>Kiem tra mat khau nguoi dung nhap co khop hash da luu khong.</summary>
        public static bool VerifyPassword(string password, string salt, string storedHash)
        {
            if (string.IsNullOrEmpty(storedHash)) return false;
            return string.Equals(HashPassword(password, salt), storedHash, StringComparison.Ordinal);
        }

        /// <summary>Sinh token dung cho xac nhan email, dat lai mat khau...</summary>
        public static string GenerateToken()
        {
            return Guid.NewGuid().ToString("N");
        }
    }
}
