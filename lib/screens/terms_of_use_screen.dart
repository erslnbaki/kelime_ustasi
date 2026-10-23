import 'package:flutter/material.dart';

class TermsOfUseScreen extends StatelessWidget {
  const TermsOfUseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kullanım Koşulları'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitle('Kullanım Koşulları'),
            _buildSubtitle('Son güncelleme: 24 Şubat 2025'),
            const SizedBox(height: 16),
            _buildParagraph(
              'Kelime Ustası uygulamasını indirerek veya kullanarak aşağıdaki '
              'kullanım koşullarını kabul etmiş sayılırsınız. Lütfen bu koşulları '
              'dikkatlice okuyunuz.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('1. Hizmet Tanımı'),
            _buildParagraph(
              'Kelime Ustası, Sirius App tarafından geliştirilen bir kelime tahmin '
              'oyunudur. Uygulama, kullanıcılara Türkçe kelime bilgilerini test etme '
              've geliştirme imkanı sunar. Oyun; günlük kelime mücadelesi, farklı '
              'zorluk seviyeleri, sıralama tabloları ve lig sistemi içermektedir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('2. Hesap ve Erişim'),
            _buildParagraph(
              'Kelime Ustası, anonim kimlik doğrulama sistemi kullanır. Uygulamayı '
              'kullanmaya başladığınızda otomatik olarak anonim bir hesap oluşturulur. '
              'Bu hesap kişisel bilgilerinizle ilişkilendirilmez.\n\n'
              'Uygulamayı kaldırmanız veya cihaz verilerini silmeniz durumunda '
              'oyun ilerlemeniz ve satın alımlarınız (VIP abonelik hariç) '
              'kaybolabilir. VIP aboneliğiniz, "Satın Alımları Geri Yükle" '
              'özelliği ile kurtarılabilir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('3. Oyun İçi Para Birimi'),
            _buildParagraph(
              'Uygulama, "altın" ve "elmas" adında sanal para birimleri içerir. '
              'Bu sanal para birimleri:\n'
              '- Oyun içi aktivitelerle (oyun kazanma, günlük giriş, hediye kutusu, '
              'reklam izleme) kazanılabilir\n'
              '- Oyun içi öğeler (avatar, tema) satın almak için kullanılabilir\n'
              '- Gerçek para değeri taşımaz ve nakde çevrilemez\n'
              '- Başka kullanıcılara transfer edilemez\n'
              '- Hesap kaybı durumunda iade edilmez',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('4. VIP Abonelik'),
            _buildParagraph(
              '4.1 Kelime Ustası, isteğe bağlı aylık VIP abonelik hizmeti sunar.\n\n'
              '4.2 VIP abonelik aşağıdaki avantajları sağlar:\n'
              '- Reklamsız oyun deneyimi\n'
              '- Günlük bonus altın\n'
              '- Aktivasyon elmas bonusu\n'
              '- VIP özel tema erişimi\n'
              '- Ekstra günlük ipucu hakkı\n\n'
              '4.3 Abonelik, Google Play Store veya Apple App Store üzerinden '
              'işlenir. Ödeme, satın alma onayı sırasında hesabınızdan tahsil edilir.\n\n'
              '4.4 Abonelik, mevcut dönemin bitiminden en az 24 saat önce iptal '
              'edilmediği takdirde otomatik olarak yenilenir.\n\n'
              '4.5 Aboneliğinizi Google Play Store veya Apple App Store ayarlarından '
              'istediğiniz zaman iptal edebilirsiniz. İptal durumunda, mevcut '
              'abonelik döneminizin sonuna kadar VIP avantajlarından yararlanmaya '
              'devam edersiniz.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('5. Reklamlar'),
            _buildParagraph(
              'Kelime Ustası, ücretsiz kullanıcılara reklam gösterebilir. '
              'Reklamlar, üçüncü taraf reklam ağları tarafından sunulur. '
              'VIP aboneler reklamsız deneyimden yararlanır.\n\n'
              'Bazı oyun içi ödüller (ek altın, ücretsiz oyun hakkı) isteğe '
              'bağlı olarak reklam izleme karşılığında kazanılabilir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('6. Sıralama ve Lig Sistemi'),
            _buildParagraph(
              'Uygulama, haftalık bazda sıfırlanan bir sıralama ve lig sistemi '
              'içerir. Sıralama tablosunda görüntü adınız ve avatar bilginiz '
              'diğer oyunculara görünür olabilir. Görüntü adı belirlemezseniz, '
              'anonim olarak görünürsünüz.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('7. Kabul Edilebilir Kullanım'),
            _buildParagraph(
              'Aşağıdaki davranışlar yasaktır:\n'
              '- Uygulamayı hacklemeye, tersine mühendislik yapmaya veya '
              'kaynak kodunu çıkarmaya çalışmak\n'
              '- Hile, bot veya otomatik araçlar kullanmak\n'
              '- Sıralama sistemini manipüle etmek\n'
              '- Uygulamayı yasadışı amaçlarla kullanmak\n'
              '- Diğer kullanıcıların deneyimini olumsuz etkileyecek '
              'davranışlarda bulunmak\n\n'
              'Bu kuralların ihlali durumunda hesabınız askıya alınabilir '
              'veya kalıcı olarak kapatılabilir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('8. Fikri Mülkiyet'),
            _buildParagraph(
              'Kelime Ustası uygulaması ve içeriği (tasarım, grafikler, sesler, '
              'yazılım kodu) Sirius App\'ın fikri mülkiyetidir. Uygulamanın '
              'herhangi bir bölümünü izinsiz kopyalamak, dağıtmak veya '
              'değiştirmek yasaktır.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('9. Sorumluluk Sınırlaması'),
            _buildParagraph(
              'Uygulama "olduğu gibi" sunulmaktadır. Sirius App:\n'
              '- Uygulamanın kesintisiz veya hatasız çalışacağını garanti etmez\n'
              '- Sunucu bakımı veya teknik sorunlar nedeniyle oluşabilecek '
              'geçici erişim kesintilerinden sorumlu tutulamaz\n'
              '- Cihaz veya internet bağlantısı kaynaklı sorunlardan sorumlu değildir\n'
              '- Oyun dengesini ve kurallarını herhangi bir zamanda değiştirme '
              'hakkını saklı tutar',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('10. Değişiklikler'),
            _buildParagraph(
              'Bu kullanım koşullarını herhangi bir zamanda güncelleme hakkımız '
              'saklıdır. Önemli değişikliklerde uygulama içi bildirimle '
              'kullanıcılarımızı bilgilendireceğiz. Uygulamayı kullanmaya devam '
              'etmeniz, güncel koşulları kabul ettiğiniz anlamına gelir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('11. Uygulanacak Hukuk'),
            _buildParagraph(
              'Bu kullanım koşulları, Türkiye Cumhuriyeti yasalarına tabidir. '
              'Herhangi bir uyuşmazlık durumunda Türkiye mahkemeleri yetkilidir.',
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('12. İletişim'),
            _buildParagraph(
              'Kullanım koşullarımız hakkında sorularınız için bizimle '
              'aşağıdaki adresten iletişime geçebilirsiniz:\n\n'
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
