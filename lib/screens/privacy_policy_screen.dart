import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gizlilik Politikası'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Gizlilik Politikası'),
            _buildSubtitle('Son güncelleme: 24 Şubat 2025'),
            const SizedBox(height: 16),
            _buildParagraph(
              'Sirius App olarak, Kelime Ustası uygulamasını kullanan kullanıcılarımızın '
              'gizliliğini önemsiyoruz. Bu gizlilik politikası, uygulamamızı kullanırken '
              'hangi bilgilerin toplandığını, nasıl kullanıldığını ve nasıl korunduğunu '
              'açıklamaktadır.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('1. Toplanan Bilgiler'),
            _buildBoldText('1.1 Otomatik Olarak Toplanan Bilgiler'),
            _buildParagraph(
              'Uygulamamız, hesap oluşturmak için e-posta veya telefon numarası gibi '
              'kişisel bilgilerinizi talep etmez. Anonim kimlik doğrulama yöntemi '
              'kullanılarak size benzersiz bir anonim kullanıcı kimliği atanır. Bu kimlik, '
              'kişisel bilgilerinizle ilişkilendirilmez.',
            ),
            _buildBoldText('1.2 Oyun Verileri'),
            _buildParagraph(
              'Oyun deneyiminizi iyileştirmek ve sıralama sistemini yönetmek amacıyla '
              'aşağıdaki veriler toplanır ve sunucularımızda saklanır:\n'
              '- Oyun istatistikleri (oynanan oyun sayısı, kazanma oranı)\n'
              '- Haftalık skor ve lig bilgisi\n'
              '- Seviye ve deneyim puanı\n'
              '- Seçilen avatar bilgisi\n'
              '- Görüntü adı (isteğe bağlı olarak ayarlarsanız)',
            ),
            _buildBoldText('1.3 Cihaz Üzerinde Saklanan Veriler'),
            _buildParagraph(
              'Aşağıdaki veriler yalnızca cihazınızda (yerel depolama) saklanır ve '
              'sunucularımıza gönderilmez:\n'
              '- Oyun içi para birimi bakiyeleri (altın, elmas)\n'
              '- Sahip olunan avatar ve tema bilgileri\n'
              '- Uygulama ayarları (ses, müzik, bildirim tercihleri)\n'
              '- Günlük giriş ve hediye kutusu takibi',
            ),
            _buildBoldText('1.4 Reklam Kimliği'),
            _buildParagraph(
              'Uygulamamız, reklam hizmetleri için cihazınızın reklam kimliğini (Advertising ID) '
              'kullanabilir. Bu kimlik, size daha alakalı reklamlar göstermek amacıyla '
              'kullanılır ve cihazınızın ayarlarından sıfırlanabilir veya devre dışı bırakılabilir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('2. Bilgilerin Kullanım Amacı'),
            _buildParagraph(
              'Toplanan bilgiler aşağıdaki amaçlarla kullanılır:\n'
              '- Oyun deneyiminizi sağlamak ve geliştirmek\n'
              '- Sıralama tabloları ve lig sistemini yönetmek\n'
              '- Uygulama içi satın alımları işlemek (VIP üyelik)\n'
              '- Günlük hatırlatma bildirimleri göndermek (izniniz dahilinde)\n'
              '- Uygulamayı iyileştirmek için anonim kullanım istatistikleri oluşturmak',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('3. Üçüncü Taraf Hizmetler'),
            _buildParagraph(
              'Uygulamamız aşağıdaki üçüncü taraf hizmetlerini kullanmaktadır:\n\n'
              'Supabase: Anonim kimlik doğrulama ve oyun verilerinin bulut üzerinde '
              'saklanması için kullanılır. Supabase\'in gizlilik politikası için '
              'kendi web sitelerini ziyaret edebilirsiniz.\n\n'
              'RevenueCat: VIP abonelik işlemlerinin yönetimi için kullanılır. '
              'Ödeme bilgileriniz doğrudan Google Play veya App Store tarafından '
              'işlenir; uygulamamız ödeme bilgilerinizi görmez veya saklamaz.\n\n'
              'Google AdMob: Reklam gösterimi için kullanılabilir. '
              'Google\'ın gizlilik uygulamaları hakkında bilgi almak için '
              'Google Gizlilik Politikası\'nı inceleyebilirsiniz.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('4. Veri Güvenliği'),
            _buildParagraph(
              'Verilerinizin güvenliğini sağlamak için endüstri standardı güvenlik '
              'önlemleri uygulanmaktadır. Sunucu iletişimleri şifreli bağlantılar '
              '(HTTPS/TLS) üzerinden gerçekleştirilir. Ancak internet üzerinden '
              'hiçbir veri iletim yönteminin %100 güvenli olmadığını hatırlatmak isteriz.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('5. Çocukların Gizliliği'),
            _buildParagraph(
              'Kelime Ustası, her yaş grubuna uygun bir kelime oyunudur. '
              '13 yaşın altındaki çocuklardan bilerek kişisel bilgi toplamayız. '
              'Uygulamamız anonim kimlik doğrulama kullandığından, herhangi bir '
              'kişisel bilgi (ad, e-posta, telefon vb.) talep edilmemektedir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('6. Bildirimler'),
            _buildParagraph(
              'Uygulamamız, günün kelimesi ve günlük hediye kutusu gibi günlük '
              'içerikler hakkında size bildirim gönderebilir. Bu bildirimler tamamen '
              'isteğe bağlıdır ve uygulama ayarlarından her zaman kapatılabilir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('7. Kullanıcı Hakları'),
            _buildParagraph(
              'Aşağıdaki haklara sahipsiniz:\n'
              '- Bildirim tercihlerinizi istediğiniz zaman değiştirebilirsiniz\n'
              '- Reklam kimliğinizi cihaz ayarlarından sıfırlayabilirsiniz\n'
              '- Uygulamayı kaldırarak cihazınızdaki tüm yerel verileri silebilirsiniz\n'
              '- Sunucuda saklanan verilerinizin silinmesini talep edebilirsiniz',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('8. Politika Değişiklikleri'),
            _buildParagraph(
              'Bu gizlilik politikasını zaman zaman güncelleyebiliriz. Önemli '
              'değişiklikler yapıldığında uygulama içi bildirim ile sizi '
              'bilgilendireceğiz. Güncel politikayı her zaman uygulama ayarlarından '
              'görüntüleyebilirsiniz.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('9. İletişim'),
            _buildParagraph(
              'Gizlilik politikamız hakkında sorularınız veya talepleriniz için '
              'bizimle aşağıdaki adresten iletişime geçebilirsiniz:\n\n'
              'E-posta: info@siriusappsco.com',
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildSubtitle(String text) {
    return Text(
      text,
      style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildBoldText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, height: 1.5),
      ),
    );
  }
}
