require('dotenv').config();
const express = require('express');
const { createClient } = require('@supabase/supabase-js');
const multer = require('multer');
const cors = require('cors');

const app = express();
const upload = multer({ storage: multer.memoryStorage() }); // Handle files in memory
app.use(cors());
app.use(express.json());

// Initialize Supabase
const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_KEY);
const BUCKET = 'contact-images';

// 1. GET Contacts
app.get('/contacts', async (req, res) => {
    const { data, error } = await supabase.from('contacts').select('*').order('id', { ascending: false });
    if (error) return res.status(500).json({ error: error.message });
    res.json(data);
});

// 2. CREATE Contact (with Image)
app.post('/contacts', upload.single('image'), async (req, res) => {
    // 1. Extract new fields from body
    const { name, phone, dateOfBirth, credit } = req.body;
    const file = req.file;
    let imageUrl = null;

    if (file) {
        const fileName = `${Date.now()}_${file.originalname}`;
        const { error: uploadError } = await supabase.storage
            .from(BUCKET)
            .upload(fileName, file.buffer, { contentType: file.mimetype });

        if (uploadError) return res.status(500).json({ error: uploadError.message });

        const { data: urlData } = supabase.storage.from(BUCKET).getPublicUrl(fileName);
        imageUrl = urlData.publicUrl;
    }

    // 2. Insert with new fields (map camelCase JS to snake_case DB)
    const { data, error } = await supabase
        .from('contacts')
        .insert([{
            name,
            phone,
            image_url: imageUrl,
            date_of_birth: dateOfBirth, // Expecting 'YYYY-MM-DD'
            credit: credit              // Expecting a number/string
        }])
        .select();

    if (error) return res.status(500).json({ error: error.message });
    res.json(data[0]);
});

// 3. DELETE Contact
app.delete('/contacts/:id', async (req, res) => {
    const { id } = req.params;
    const { error } = await supabase.from('contacts').delete().eq('id', id);
    if (error) return res.status(500).json({ error: error.message });
    res.json({ message: 'Deleted' });
});

// 4. UPDATE Contact
app.put('/contacts/:id', upload.single('image'), async (req, res) => {
    const { id } = req.params;
    const { name, phone, dateOfBirth, credit } = req.body;
    const file = req.file;

    const updateData = {
        name,
        phone,
        date_of_birth: dateOfBirth === 'null' ? null : dateOfBirth,
        credit: credit
    };

    // Only upload and update image_url if a new file was sent
    if (file) {
        const fileName = `${Date.now()}_${file.originalname}`;
        const { error: uploadError } = await supabase.storage
            .from(BUCKET)
            .upload(fileName, file.buffer, { contentType: file.mimetype });

        if (uploadError) return res.status(500).json({ error: uploadError.message });

        const { data: urlData } = supabase.storage.from(BUCKET).getPublicUrl(fileName);
        updateData.image_url = urlData.publicUrl;
    }

    const { data, error } = await supabase
        .from('contacts')
        .update(updateData)
        .eq('id', id)
        .select();

    if (error) return res.status(500).json({ error: error.message });
    res.json(data[0]);
});

// ... existing imports and setup

// --- VOUCHER ROUTES ---

// 1. GET Vouchers (with Details and Contact info)
app.get('/vouchers', async (req, res) => {
    const { data, error } = await supabase
        .from('vouchers')
        .select(`
      *,
      voucher_details (
        id,
        credit_to_add,
        contact:contacts (id, name, phone)
      )
    `)
        .order('id', { ascending: false });

    if (error) return res.status(500).json({ error: error.message });
    res.json(data);
});

// 2. CREATE Voucher (Transaction-like logic)
app.post('/vouchers', async (req, res) => {
    const { voucherCode, description, dateOfIssue, details } = req.body;
    // 'details' is expected to be an array: [{ contactId: 1, creditToAdd: 50 }, ...]

    // A. Insert Voucher
    const { data: voucherData, error: voucherError } = await supabase
        .from('vouchers')
        .insert([{
            voucher_code: voucherCode,
            description,
            date_of_issue: dateOfIssue
        }])
        .select()
        .single();

    if (voucherError) return res.status(500).json({ error: voucherError.message });

    const voucherId = voucherData.id;

    // B. Insert Details (if any)
    if (details && details.length > 0) {
        const formattedDetails = details.map(d => ({
            voucher_id: voucherId,
            contact_id: d.contactId,
            credit_to_add: d.creditToAdd
        }));

        const { error: detailsError } = await supabase
            .from('voucher_details')
            .insert(formattedDetails);

        if (detailsError) {
            // Optional: Clean up the orphan voucher if details fail
            await supabase.from('vouchers').delete().eq('id', voucherId);
            return res.status(500).json({ error: detailsError.message });
        }
    }

    // C. Return the full object
    const { data: finalData } = await supabase
        .from('vouchers')
        .select('*, voucher_details(*, contact:contacts(*))')
        .eq('id', voucherId)
        .single();

    res.json(finalData);
});

// 3. DELETE Voucher (Cascade will handle details)
app.delete('/vouchers/:id', async (req, res) => {
    const { id } = req.params;
    const { error } = await supabase.from('vouchers').delete().eq('id', id);
    if (error) return res.status(500).json({ error: error.message });
    res.json({ message: 'Deleted' });
});

const PORT = 3000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));