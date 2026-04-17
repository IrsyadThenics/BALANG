/**
 * Simpan kode ini di folder functions/index.js jika Anda menggunakan Firebase Cloud Functions.
 * Kode ini akan mendeteksi setiap ada laporan baru di Firestore dan mengirimkan 
 * notifikasi ke semua pengguna yang berlangganan topik 'all_reports'.
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');
admin.initializeApp();

exports.sendNotificationOnNewReport = functions.firestore
    .document('reports/{reportId}')
    .onCreate(async (snapshot, context) => {
        const data = snapshot.data();
        
        const payload = {
            notification: {
                title: `Barang ${data.category} Baru!`,
                body: `${data.title} baru saja dilaporkan di ${data.location}`,
            },
            android: {
                notification: {
                    channelId: 'high_importance_channel', // Harus sama dengan di Flutter
                    priority: 'high',
                    sound: 'default',
                },
            },
            topic: 'all_reports', // Topik yang diikuti oleh aplikasi Flutter
        };

        try {
            await admin.messaging().send(payload);
            console.log('Notifikasi berhasil dikirim ke topik all_reports');
        } catch (error) {
            console.error('Gagal mengirim notifikasi:', error);
        }
    });
