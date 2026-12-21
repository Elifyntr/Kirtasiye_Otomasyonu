using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Windows.Forms;


namespace otomasyonkirtasiye
{
    public partial class Form1 : Form
    {
        private readonly string _connString =
            ConfigurationManager.ConnectionStrings["KirtasiyeConn"].ConnectionString;

        private int _seciliSaleId = 0;

        public Form1()
        {
            InitializeComponent();
        }

        private void Form1_Load(object sender, EventArgs e)
        {
            UrunleriYukle();
            MusterileriYukle();
            SatislariListele();
        }

        private void UrunleriYukle()
        {
            using (SqlConnection conn = new SqlConnection(_connString))
            using (SqlDataAdapter da = new SqlDataAdapter(
                "SELECT product_id, product_name FROM Table_Products ORDER BY product_name", conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                cmbUrun.DisplayMember = "product_name";
                cmbUrun.ValueMember = "product_id";
                cmbUrun.DataSource = dt;
            }
        }

        private void MusterileriYukle()
        {
            using (SqlConnection conn = new SqlConnection(_connString))
            using (SqlDataAdapter da = new SqlDataAdapter(
                "SELECT customer_id, full_name FROM Table_Customers ORDER BY full_name", conn))
            {
                DataTable dt = new DataTable();
                da.Fill(dt);
                cmbMusteri.DisplayMember = "full_name";
                cmbMusteri.ValueMember = "customer_id";
                cmbMusteri.DataSource = dt;
            }
        }

        private void SatislariListele()
        {
            using (SqlConnection conn = new SqlConnection(_connString))
            using (SqlCommand cmd = new SqlCommand("sp_select_Table_Sales", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    dgvSatislar.DataSource = dt;
                }
            }
        }

        private void btnListele_Click(object sender, EventArgs e)
        {
            SatislariListele();
        }

        private void btnEkle_Click(object sender, EventArgs e)
        {
            if (!int.TryParse(txtAdet.Text.Trim(), out int adet) || adet <= 0)
            {
                MessageBox.Show("Geçerli bir adet gir.");
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(_connString))
                using (SqlCommand cmd = new SqlCommand("sp_insert_Table_Sales", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@product_id", SqlDbType.Int).Value = Convert.ToInt32(cmbUrun.SelectedValue);
                    cmd.Parameters.Add("@customer_id", SqlDbType.Int).Value = Convert.ToInt32(cmbMusteri.SelectedValue);
                    cmd.Parameters.Add("@quantity", SqlDbType.Int).Value = adet;

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                txtAdet.Clear();
                SatislariListele();
                MessageBox.Show("Satış eklendi ve stok güncellendi.");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Hata: " + ex.Message);
            }
        }

        private void dgvSatislar_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            if (e.RowIndex < 0) return;

            DataGridViewRow row = dgvSatislar.Rows[e.RowIndex];
            _seciliSaleId = Convert.ToInt32(row.Cells["sale_id"].Value);
            cmbUrun.SelectedValue = Convert.ToInt32(row.Cells["product_id"].Value);
            cmbMusteri.SelectedValue = Convert.ToInt32(row.Cells["customer_id"].Value);
            txtAdet.Text = row.Cells["quantity"].Value.ToString();
        }

        private void btnGuncelle_Click(object sender, EventArgs e)
        {
            if (_seciliSaleId == 0)
            {
                MessageBox.Show("Önce tablodan bir satış seç.");
                return;
            }

            if (!int.TryParse(txtAdet.Text.Trim(), out int adet) || adet <= 0)
            {
                MessageBox.Show("Geçerli bir adet gir.");
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(_connString))
                using (SqlCommand cmd = new SqlCommand("sp_update_Table_Sales", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@sale_id", SqlDbType.Int).Value = _seciliSaleId;
                    cmd.Parameters.Add("@quantity", SqlDbType.Int).Value = adet;

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                SatislariListele();
                MessageBox.Show("Satış güncellendi.");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Hata: " + ex.Message);
            }
        }

        private void btnSil_Click(object sender, EventArgs e)
        {
            if (_seciliSaleId == 0)
            {
                MessageBox.Show("Önce tablodan bir satış seç.");
                return;
            }

            try
            {
                using (SqlConnection conn = new SqlConnection(_connString))
                using (SqlCommand cmd = new SqlCommand("sp_delete_Table_Sales", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@sale_id", SqlDbType.Int).Value = _seciliSaleId;

                    conn.Open();
                    cmd.ExecuteNonQuery();
                }

                _seciliSaleId = 0;
                txtAdet.Clear();
                SatislariListele();
                MessageBox.Show("Satış silindi ve stok iade edildi.");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Hata: " + ex.Message);
            }
        }

        private void dgvSatislar_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }

        private void btnLİstele_Click(object sender, EventArgs e)
        {

        }

        private void txtAdet_TextChanged(object sender, EventArgs e)
        {

        }
    }
}