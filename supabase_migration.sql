-- ============================================
-- KELİME USTASI - Supabase Veritabanı Kurulumu
-- ============================================
-- Bu SQL'i Supabase Dashboard > SQL Editor'da çalıştırın.

-- 1. Profiller tablosu
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT DEFAULT 'Oyuncu',
  avatar_id TEXT DEFAULT 'gariban_koylu',
  level INT DEFAULT 1,
  current_league INT DEFAULT 1,  -- 1=Bronz, 2=Gümüş, 3=Altın, 4=Platin, 5=Elmas, 6=Usta, 7=Şahane
  weekly_score INT DEFAULT 0,
  total_games INT DEFAULT 0,
  total_wins INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- 2. Yeni kullanıcı kaydolduğunda otomatik profil oluştur
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id)
  VALUES (new.id)
  ON CONFLICT (id) DO NOTHING;
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger: auth.users'a INSERT olunca profil oluştur
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 3. Row Level Security (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Herkes profilleri okuyabilir (leaderboard için)
CREATE POLICY "Profiles are viewable by everyone"
  ON profiles FOR SELECT
  USING (true);

-- Kullanıcı sadece kendi profilini güncelleyebilir
CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Kullanıcı kendi profilini ekleyebilir (upsert için)
CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- 4. Haftalık skor ekleme fonksiyonu (atomic)
CREATE OR REPLACE FUNCTION add_weekly_score(user_id UUID, score_to_add INT)
RETURNS void AS $$
BEGIN
  UPDATE profiles
  SET weekly_score = weekly_score + score_to_add,
      updated_at = now()
  WHERE id = user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 5. Haftalık lig reset fonksiyonu
-- Her Pazartesi çalıştırılacak: top 3 yükselir, alt 3 düşer, skorlar sıfırlanır
CREATE OR REPLACE FUNCTION weekly_league_reset()
RETURNS void AS $$
DECLARE
  league_id INT;
  player_count INT;
BEGIN
  -- Her lig için yükselme/düşme işlemi
  FOR league_id IN 1..7 LOOP
    -- Bu ligdeki oyuncu sayısını kontrol et
    SELECT COUNT(*) INTO player_count
    FROM profiles WHERE current_league = league_id;

    -- En az 6 oyuncu yoksa yükselme/düşme yapma
    IF player_count < 6 THEN
      CONTINUE;
    END IF;

    -- Top 3: bir üst lige yükselt (max 7)
    IF league_id < 7 THEN
      UPDATE profiles SET current_league = current_league + 1
      WHERE id IN (
        SELECT id FROM profiles
        WHERE current_league = league_id AND weekly_score > 0
        ORDER BY weekly_score DESC
        LIMIT 3
      );
    END IF;

    -- Alt 3: bir alt lige düşür (min 1)
    IF league_id > 1 THEN
      UPDATE profiles SET current_league = current_league - 1
      WHERE id IN (
        SELECT id FROM profiles
        WHERE current_league = league_id
        ORDER BY weekly_score ASC
        LIMIT 3
      );
    END IF;
  END LOOP;

  -- Tüm haftalık skorları sıfırla
  UPDATE profiles SET weekly_score = 0, updated_at = now();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 6. Kullanıcı verisi yedekleme kolonu (Google Sign-In ile geri yükleme için)
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS user_data JSONB;

-- 7. İndeksler (performans için)
CREATE INDEX IF NOT EXISTS idx_profiles_league_score
  ON profiles (current_league, weekly_score DESC);

CREATE INDEX IF NOT EXISTS idx_profiles_weekly_score
  ON profiles (weekly_score DESC);

-- 8. Arkadas sistemi
CREATE TABLE IF NOT EXISTS friendships (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  friend_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  status TEXT DEFAULT 'pending', -- pending, accepted, rejected
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, friend_id)
);

ALTER TABLE friendships ENABLE ROW LEVEL SECURITY;

-- Kullanici kendi arkadasliklarini gorebilir
CREATE POLICY "Users can view own friendships"
  ON friendships FOR SELECT
  USING (auth.uid() = user_id OR auth.uid() = friend_id);

-- Kullanici arkadaslik istegi gonderebilir
CREATE POLICY "Users can send friend requests"
  ON friendships FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Kullanici kendi arkadasliklarini guncelleyebilir (kabul/red)
CREATE POLICY "Users can update own friendships"
  ON friendships FOR UPDATE
  USING (auth.uid() = friend_id);

-- Kullanici kendi arkadasliklarini silebilir
CREATE POLICY "Users can delete own friendships"
  ON friendships FOR DELETE
  USING (auth.uid() = user_id OR auth.uid() = friend_id);

-- Profiles tablosuna friend_code ekle (benzersiz arkadas kodu)
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS friend_code TEXT UNIQUE;

-- Yeni kullanici icin rastgele arkadas kodu olustur
CREATE OR REPLACE FUNCTION generate_friend_code()
RETURNS TEXT AS $$
DECLARE
  code TEXT;
  exists BOOLEAN;
BEGIN
  LOOP
    code := upper(substr(md5(random()::text), 1, 6));
    SELECT COUNT(*) > 0 INTO exists FROM profiles WHERE friend_code = code;
    IF NOT exists THEN
      RETURN code;
    END IF;
  END LOOP;
END;
$$ LANGUAGE plpgsql;

CREATE INDEX IF NOT EXISTS idx_friendships_user ON friendships(user_id);
CREATE INDEX IF NOT EXISTS idx_friendships_friend ON friendships(friend_id);
CREATE INDEX IF NOT EXISTS idx_profiles_friend_code ON profiles(friend_code);

-- ============================================
-- CRON JOB: Haftalık reset (opsiyonel)
-- ============================================
-- Supabase'de pg_cron aktifse aşağıdaki satırı çalıştırın:
-- Her Pazar 21:00 UTC = Pazartesi 00:00 UTC+3 (Türkiye)
--
-- SELECT cron.schedule(
--   'weekly-league-reset',
--   '0 21 * * 0',
--   'SELECT weekly_league_reset()'
-- );
--
-- pg_cron yoksa Supabase Edge Function veya
-- harici bir cron servisi (cron-job.org vb.) kullanabilirsiniz.
-- Endpoint: Supabase Edge Function → SELECT weekly_league_reset()

-- ============================================
-- 9. SOHBET (MESAJLASMA) SİSTEMİ
-- ============================================

CREATE TABLE IF NOT EXISTS messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  sender_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  receiver_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

-- Kullanici kendi mesajlarini gorebilir (gonderdigi veya aldigi)
CREATE POLICY "Users can view own messages"
  ON messages FOR SELECT
  USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

-- Kullanici mesaj gonderebilir
CREATE POLICY "Users can send messages"
  ON messages FOR INSERT
  WITH CHECK (auth.uid() = sender_id);

-- Alici mesaji okundu olarak isaretleyebilir
CREATE POLICY "Users can mark messages as read"
  ON messages FOR UPDATE
  USING (auth.uid() = receiver_id);

CREATE INDEX IF NOT EXISTS idx_messages_sender ON messages(sender_id);
CREATE INDEX IF NOT EXISTS idx_messages_receiver ON messages(receiver_id);
CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages(sender_id, receiver_id, created_at DESC);
