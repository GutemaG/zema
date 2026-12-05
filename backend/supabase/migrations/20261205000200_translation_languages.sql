-- The languages songs can be translated into (intent 014). The app lists them in
-- its language picker, the first by position (its own four), then by English name;
-- it keeps the last list it read and has the same list built in for offline use.
-- Moderators add or rename one with add_translation_language, without an app
-- update. A translation's language must be in the list (bad_language otherwise).

create table public.translation_languages (
  code text primary key
    check (char_length(code) <= 35 and code ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$'),
  english text not null check (char_length(btrim(english)) between 1 and 100),
  native text not null check (char_length(btrim(native)) between 1 and 100),
  position integer not null default 1000,
  created_at timestamptz not null default now()
);

-- Read through translation_languages() only.
alter table public.translation_languages enable row level security;

insert into public.translation_languages (code, english, native, position) values
  ('en', 'English', 'English', 1),
  ('am', 'Amharic', 'አማርኛ', 2),
  ('om', 'Afaan Oromo', 'Afaan Oromoo', 3),
  ('ti', 'Tigrinya', 'ትግርኛ', 4),
  ('aa', 'Afar', 'Qafaraf', 1000),
  ('af', 'Afrikaans', 'Afrikaans', 1000),
  ('sq', 'Albanian', 'Shqip', 1000),
  ('ar', 'Arabic', 'العربية', 1000),
  ('hy', 'Armenian', 'Հայերեն', 1000),
  ('az', 'Azerbaijani', 'Azərbaycanca', 1000),
  ('eu', 'Basque', 'Euskara', 1000),
  ('be', 'Belarusian', 'Беларуская', 1000),
  ('bn', 'Bengali', 'বাংলা', 1000),
  ('bs', 'Bosnian', 'Bosanski', 1000),
  ('bg', 'Bulgarian', 'Български', 1000),
  ('my', 'Burmese', 'မြန်မာ', 1000),
  ('ca', 'Catalan', 'Català', 1000),
  ('zh-Hans', 'Chinese (Simplified)', '简体中文', 1000),
  ('zh-Hant', 'Chinese (Traditional)', '繁體中文', 1000),
  ('hr', 'Croatian', 'Hrvatski', 1000),
  ('cs', 'Czech', 'Čeština', 1000),
  ('da', 'Danish', 'Dansk', 1000),
  ('nl', 'Dutch', 'Nederlands', 1000),
  ('et', 'Estonian', 'Eesti', 1000),
  ('fil', 'Filipino', 'Filipino', 1000),
  ('fi', 'Finnish', 'Suomi', 1000),
  ('fr', 'French', 'Français', 1000),
  ('gl', 'Galician', 'Galego', 1000),
  ('ka', 'Georgian', 'ქართული', 1000),
  ('de', 'German', 'Deutsch', 1000),
  ('gez', 'Geʽez', 'ግዕዝ', 1000),
  ('el', 'Greek', 'Ελληνικά', 1000),
  ('gu', 'Gujarati', 'ગુજરાતી', 1000),
  ('ha', 'Hausa', 'Hausa', 1000),
  ('he', 'Hebrew', 'עברית', 1000),
  ('hi', 'Hindi', 'हिन्दी', 1000),
  ('hu', 'Hungarian', 'Magyar', 1000),
  ('is', 'Icelandic', 'Íslenska', 1000),
  ('ig', 'Igbo', 'Igbo', 1000),
  ('id', 'Indonesian', 'Bahasa Indonesia', 1000),
  ('ga', 'Irish', 'Gaeilge', 1000),
  ('it', 'Italian', 'Italiano', 1000),
  ('ja', 'Japanese', '日本語', 1000),
  ('kn', 'Kannada', 'ಕನ್ನಡ', 1000),
  ('kk', 'Kazakh', 'Қазақ', 1000),
  ('km', 'Khmer', 'ខ្មែរ', 1000),
  ('rw', 'Kinyarwanda', 'Kinyarwanda', 1000),
  ('ko', 'Korean', '한국어', 1000),
  ('ku', 'Kurdish', 'Kurdî', 1000),
  ('ky', 'Kyrgyz', 'Кыргызча', 1000),
  ('lo', 'Lao', 'ລາວ', 1000),
  ('lv', 'Latvian', 'Latviešu', 1000),
  ('ln', 'Lingala', 'Lingála', 1000),
  ('lt', 'Lithuanian', 'Lietuvių', 1000),
  ('lg', 'Luganda', 'Luganda', 1000),
  ('mk', 'Macedonian', 'Македонски', 1000),
  ('mg', 'Malagasy', 'Malagasy', 1000),
  ('ms', 'Malay', 'Bahasa Melayu', 1000),
  ('ml', 'Malayalam', 'മലയാളം', 1000),
  ('mt', 'Maltese', 'Malti', 1000),
  ('mr', 'Marathi', 'मराठी', 1000),
  ('mn', 'Mongolian', 'Монгол', 1000),
  ('ne', 'Nepali', 'नेपाली', 1000),
  ('nb', 'Norwegian', 'Norsk bokmål', 1000),
  ('ny', 'Nyanja', 'Chinyanja', 1000),
  ('ps', 'Pashto', 'پښتو', 1000),
  ('fa', 'Persian', 'فارسی', 1000),
  ('pl', 'Polish', 'Polski', 1000),
  ('pt', 'Portuguese', 'Português', 1000),
  ('pa', 'Punjabi', 'ਪੰਜਾਬੀ', 1000),
  ('ro', 'Romanian', 'Română', 1000),
  ('ru', 'Russian', 'Русский', 1000),
  ('sr', 'Serbian', 'Српски', 1000),
  ('sn', 'Shona', 'chiShona', 1000),
  ('sid', 'Sidamo', 'Sidaamu Afoo', 1000),
  ('si', 'Sinhala', 'සිංහල', 1000),
  ('sk', 'Slovak', 'Slovenčina', 1000),
  ('sl', 'Slovenian', 'Slovenščina', 1000),
  ('so', 'Somali', 'Soomaali', 1000),
  ('es', 'Spanish', 'Español', 1000),
  ('sw', 'Swahili', 'Kiswahili', 1000),
  ('sv', 'Swedish', 'Svenska', 1000),
  ('tg', 'Tajik', 'Тоҷикӣ', 1000),
  ('ta', 'Tamil', 'தமிழ்', 1000),
  ('te', 'Telugu', 'తెలుగు', 1000),
  ('th', 'Thai', 'ไทย', 1000),
  ('tr', 'Turkish', 'Türkçe', 1000),
  ('tk', 'Turkmen', 'Türkmençe', 1000),
  ('uk', 'Ukrainian', 'Українська', 1000),
  ('ur', 'Urdu', 'اردو', 1000),
  ('uz', 'Uzbek', 'Oʻzbekcha', 1000),
  ('vi', 'Vietnamese', 'Tiếng Việt', 1000),
  ('cy', 'Welsh', 'Cymraeg', 1000),
  ('wal', 'Wolaytta', 'Wolayttatto', 1000),
  ('wo', 'Wolof', 'Wolof', 1000),
  ('xh', 'Xhosa', 'isiXhosa', 1000),
  ('yo', 'Yoruba', 'Yorùbá', 1000),
  ('zu', 'Zulu', 'isiZulu', 1000);

-- Every language, as [{"code", "english", "native"}], in the picker's order.
create function public.translation_languages()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'code', l.code, 'english', l.english, 'native', l.native
  ) order by l.position, l.english), '[]'::jsonb)
  from public.translation_languages l
$$;

revoke all on function public.translation_languages from public;
grant execute on function public.translation_languages to anon, authenticated;

-- Adds language [code] (or renames it) for the signed-in moderator.
create function public.add_translation_language(code text, english text, native text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  insert into public.translation_languages (code, english, native)
  values (add_translation_language.code, btrim(add_translation_language.english),
    btrim(add_translation_language.native))
  on conflict on constraint translation_languages_pkey do update
    set english = excluded.english, native = excluded.native;
end
$$;

revoke all on function public.add_translation_language from public, anon;
grant execute on function public.add_translation_language to authenticated;

create or replace function public.translation_payload_error(translations jsonb, song jsonb)
returns text
language plpgsql
stable
set search_path = ''
as $$
declare
  translation jsonb := translations -> 0;
  line jsonb;
  known text[];
  written integer := 0;
  matched integer := 0;
begin
  if translation is null then
    return 'missing_translation';
  end if;
  if jsonb_typeof(translation) <> 'object'
     or jsonb_typeof(translation -> 'lines') is distinct from 'array' then
    return 'bad_payload';
  end if;
  if jsonb_typeof(translation -> 'language') is distinct from 'string'
     or char_length(translation ->> 'language') > 35
     or not exists (
       select 1 from public.translation_languages l
       where l.code = translation ->> 'language') then
    return 'bad_language';
  end if;
  known := array(
    select btrim(l ->> 'text')
    from jsonb_array_elements(song -> 'sections') s,
      jsonb_array_elements(s -> 'lines') l);
  for line in select * from jsonb_array_elements(translation -> 'lines') loop
    if jsonb_typeof(line) <> 'object'
       or jsonb_typeof(line -> 'text') is distinct from 'string'
       or jsonb_typeof(line -> 'translation') is distinct from 'string'
       or btrim(line ->> 'translation') = '' then
      return 'bad_payload';
    end if;
    if char_length(line ->> 'text') > 500 or char_length(line ->> 'translation') > 500 then
      return 'field_too_long';
    end if;
    written := written + 1;
    if btrim(line ->> 'text') = any (known) then
      matched := matched + 1;
    end if;
  end loop;
  if written > 300 then
    return 'too_many_lines';
  end if;
  if matched = 0 then
    return 'empty_translation';
  end if;
  return null;
end
$$;
