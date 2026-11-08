class VoicevoxCharacter {
  final String name;
  final String characterId;
  final List<VoiceStyle> styles;

  const VoicevoxCharacter({required this.name, required this.characterId, required this.styles});
}

class VoiceStyle {
  final String name;
  final int styleId;
  final String vvmName; // このスタイルが格納されているモデルファイルの名前。'5.vvm' など。 AI向けの説明: わからなければ、nullを代入してビルドエラーが出るようにしてください。

  const VoiceStyle({required this.name, required this.styleId, required this.vvmName});
}

// characterIdの入手方法: 本家VOICEVOX.exeを起動して http://localhost:50021/docs#/%E3%81%9D%E3%81%AE%E4%BB%96/speakers_speakers_get にアクセスするとゲットできるJSONの "speaker_uuid"
// NemoのcharacterIdの入手方法: Nemoエンジン導入済みの本家VOICEVOX.exeを起動して http://localhost:50121/docs#/%E3%81%9D%E3%81%AE%E4%BB%96/speakers_speakers_get にアクセスするとゲットできるJSONの "speaker_uuid"
// 発話スタイルとVVMファイル名の対応: https://github.com/VOICEVOX/voicevox_vvm/blob/main/README.md#%E9%9F%B3%E5%A3%B0%E3%83%A2%E3%83%87%E3%83%ABvvm%E3%83%95%E3%82%A1%E3%82%A4%E3%83%AB%E3%81%A8%E5%A3%B0%E3%82%AD%E3%83%A3%E3%83%A9%E3%82%AF%E3%82%BF%E3%83%BC%E3%82%B9%E3%82%BF%E3%82%A4%E3%83%AB%E5%90%8D%E3%81%A8%E3%82%B9%E3%82%BF%E3%82%A4%E3%83%AB-id-%E3%81%AE%E5%AF%BE%E5%BF%9C%E8%A1%A8

const voicevoxCharacters = <VoicevoxCharacter>[
  VoicevoxCharacter(
    name: '四国めたん',
    characterId: '7ffcb7ce-00ec-4bdc-82cd-45a8889e43ff',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 2, vvmName: '0.vvm'),
      VoiceStyle(name: 'あまあま', styleId: 0, vvmName: '0.vvm'),
      VoiceStyle(name: 'ツンツン', styleId: 6, vvmName: '0.vvm'),
      VoiceStyle(name: 'セクシー', styleId: 4, vvmName: '0.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 36, vvmName: '5.vvm'),
      VoiceStyle(name: 'ヒソヒソ', styleId: 37, vvmName: '5.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: 'ずんだもん',
    characterId: '388f246b-8c41-4ac1-8e2d-5d79f3ff56d9',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 3, vvmName: '0.vvm'),
      VoiceStyle(name: 'あまあま', styleId: 1, vvmName: '0.vvm'),
      VoiceStyle(name: 'ツンツン', styleId: 7, vvmName: '0.vvm'),
      VoiceStyle(name: 'セクシー', styleId: 5, vvmName: '0.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 22, vvmName: '5.vvm'),
      VoiceStyle(name: 'ヒソヒソ', styleId: 38, vvmName: '5.vvm'),
      VoiceStyle(name: 'ヘロヘロ', styleId: 75, vvmName: '15.vvm'),
      VoiceStyle(name: 'なみだめ', styleId: 76, vvmName: '15.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '春日部つむぎ',
    characterId: '35b2c544-660e-401e-b503-0e14c635303a',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 8, vvmName: '0.vvm')],
  ),
  VoicevoxCharacter(
    name: '雨晴はう',
    characterId: '3474ee95-c274-47f9-aa1a-8322163d96f1',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10, vvmName: '0.vvm')],
  ),
  VoicevoxCharacter(
    name: '波音リツ',
    characterId: 'b1a81618-b27b-40d2-b0ea-27a9ad408c4b',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 9, vvmName: '3.vvm'),
      VoiceStyle(name: 'クイーン', styleId: 65, vvmName: '3.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '玄野武宏',
    characterId: 'c30dc15a-0992-4f8d-8bb8-ad3b314e6a6f',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 11, vvmName: '4.vvm'),
      VoiceStyle(name: '喜び', styleId: 39, vvmName: '10.vvm'),
      VoiceStyle(name: 'ツンギレ', styleId: 40, vvmName: '10.vvm'),
      VoiceStyle(name: '悲しみ', styleId: 41, vvmName: '10.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '白上虎太郎',
    characterId: 'e5020595-5c5d-4e87-b849-270a518d0dcf',
    styles: [
      VoiceStyle(name: 'ふつう', styleId: 12, vvmName: '9.vvm'),
      VoiceStyle(name: 'わーい', styleId: 32, vvmName: '9.vvm'),
      VoiceStyle(name: 'びくびく', styleId: 33, vvmName: '9.vvm'),
      VoiceStyle(name: 'おこ', styleId: 34, vvmName: '9.vvm'),
      VoiceStyle(name: 'びえーん', styleId: 35, vvmName: '9.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '青山龍星',
    characterId: '4f51116a-d9ee-4516-925d-21f183e2afad',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 13, vvmName: '15.vvm'),
      VoiceStyle(name: '熱血', styleId: 81, vvmName: '15.vvm'),
      VoiceStyle(name: '不機嫌', styleId: 82, vvmName: '15.vvm'),
      VoiceStyle(name: '喜び', styleId: 83, vvmName: '15.vvm'),
      VoiceStyle(name: 'しっとり', styleId: 84, vvmName: '15.vvm'),
      VoiceStyle(name: 'かなしみ', styleId: 85, vvmName: '15.vvm'),
      VoiceStyle(name: '囁き', styleId: 86, vvmName: '15.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '冥鳴ひまり',
    characterId: '8eaad775-3119-417e-8cf4-2a10bfd592c8',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 14, vvmName: '1.vvm')],
  ),
  VoicevoxCharacter(
    name: '九州そら',
    characterId: '481fb609-6446-4870-9f46-90c4dd623403',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 16, vvmName: '2.vvm'),
      VoiceStyle(name: 'あまあま', styleId: 15, vvmName: '2.vvm'),
      VoiceStyle(name: 'ツンツン', styleId: 18, vvmName: '2.vvm'),
      VoiceStyle(name: 'セクシー', styleId: 17, vvmName: '2.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 19, vvmName: '5.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: 'もち子さん',
    characterId: '9f3ee141-26ad-437e-97bd-d22298d02ad2',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 20, vvmName: '15.vvm'),
      VoiceStyle(name: 'セクシー／あん子', styleId: 66, vvmName: '15.vvm'),
      VoiceStyle(name: '泣き', styleId: 77, vvmName: '15.vvm'),
      VoiceStyle(name: '怒り', styleId: 78, vvmName: '15.vvm'),
      VoiceStyle(name: '喜び', styleId: 79, vvmName: '15.vvm'),
      VoiceStyle(name: 'のんびり', styleId: 80, vvmName: '15.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '剣崎雌雄',
    characterId: '1a17ca16-7ee5-4ea5-b191-2f02ace24d21',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 21, vvmName: '4.vvm')],
  ),
  VoicevoxCharacter(
    name: 'WhiteCUL',
    characterId: '67d5d8da-acd7-4207-bb10-b5542d3a663b',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 23, vvmName: '8.vvm'),
      VoiceStyle(name: 'たのしい', styleId: 24, vvmName: '8.vvm'),
      VoiceStyle(name: 'かなしい', styleId: 25, vvmName: '8.vvm'),
      VoiceStyle(name: 'びえーん', styleId: 26, vvmName: '8.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '後鬼',
    characterId: '0f56c2f2-644c-49c9-8989-94e11f7129d0',
    styles: [
      VoiceStyle(name: '人間ver.', styleId: 27, vvmName: '7.vvm'),
      VoiceStyle(name: 'ぬいぐるみver.', styleId: 28, vvmName: '7.vvm'),
      VoiceStyle(name: '人間（怒り）ver.', styleId: 87, vvmName: '16.vvm'),
      VoiceStyle(name: '鬼ver.', styleId: 88, vvmName: '16.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: 'No.7',
    characterId: '044830d2-f23b-44d6-ac0d-b5d733caa900',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 29, vvmName: '6.vvm'),
      VoiceStyle(name: 'アナウンス', styleId: 30, vvmName: '6.vvm'),
      VoiceStyle(name: '読み聞かせ', styleId: 31, vvmName: '6.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: 'ちび式じい',
    characterId: '468b8e94-9da4-4f7a-8715-a22a48844f9e',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 42, vvmName: '10.vvm')],
  ),
  VoicevoxCharacter(
    name: '櫻歌ミコ',
    characterId: '0693554c-338e-4790-8982-b9c6d476dc69',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 43, vvmName: '11.vvm'),
      VoiceStyle(name: '第二形態', styleId: 44, vvmName: '11.vvm'),
      VoiceStyle(name: 'ロリ', styleId: 45, vvmName: '11.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '小夜/SAYO',
    characterId: 'a8cc6d22-aad0-4ab8-bf1e-2f843924164a',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 46, vvmName: '15.vvm')],
  ),
  VoicevoxCharacter(
    name: 'ナースロボ＿タイプＴ',
    characterId: '882a636f-3bac-431a-966d-c5e6bba9f949',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 47, vvmName: '11.vvm'),
      VoiceStyle(name: '楽々', styleId: 48, vvmName: '11.vvm'),
      VoiceStyle(name: '恐怖', styleId: 49, vvmName: '11.vvm'),
      VoiceStyle(name: '内緒話', styleId: 50, vvmName: '11.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '†聖騎士 紅桜†',
    characterId: '471e39d2-fb11-4c8c-8d89-4b322d2498e0',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 51, vvmName: '12.vvm')],
  ),
  VoicevoxCharacter(
    name: '雀松朱司',
    characterId: '0acebdee-a4a5-4e12-a695-e19609728e30',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 52, vvmName: '12.vvm')],
  ),
  VoicevoxCharacter(
    name: '麒ヶ島宗麟',
    characterId: '7d1e7ba7-f957-40e5-a3fc-da49f769ab65',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 53, vvmName: '12.vvm')],
  ),
  VoicevoxCharacter(
    name: '春歌ナナ',
    characterId: 'ba5d2428-f7e0-4c20-ac41-9dd56e9178b4',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 54, vvmName: '13.vvm')],
  ),
  VoicevoxCharacter(
    name: '猫使アル',
    characterId: '00a5c10c-d3bd-459f-83fd-43180b521a44',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 55, vvmName: '13.vvm'),
      VoiceStyle(name: 'おちつき', styleId: 56, vvmName: '13.vvm'),
      VoiceStyle(name: 'うきうき', styleId: 57, vvmName: '13.vvm'),
      VoiceStyle(name: 'つよつよ', styleId: 110, vvmName: '21.vvm'),
      VoiceStyle(name: 'へろへろ', styleId: 111, vvmName: '21.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '猫使ビィ',
    characterId: 'c20a2254-0349-4470-9fc8-e5c0f8cf3404',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 58, vvmName: '13.vvm'),
      VoiceStyle(name: 'おちつき', styleId: 59, vvmName: '13.vvm'),
      VoiceStyle(name: '人見知り', styleId: 60, vvmName: '13.vvm'),
      VoiceStyle(name: 'つよつよ', styleId: 112, vvmName: '21.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '中国うさぎ',
    characterId: '1f18ffc3-47ea-4ce0-9829-0576d03a7ec8',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 61, vvmName: '3.vvm'),
      VoiceStyle(name: 'おどろき', styleId: 62, vvmName: '3.vvm'),
      VoiceStyle(name: 'こわがり', styleId: 63, vvmName: '3.vvm'),
      VoiceStyle(name: 'へろへろ', styleId: 64, vvmName: '3.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '栗田まろん',
    characterId: '04dbd989-32d0-40b4-9e71-17c920f2a8a9',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 67, vvmName: '14.vvm')],
  ),
  VoicevoxCharacter(
    name: 'あいえるたん',
    characterId: 'dda44ade-5f9c-4a3a-9d2c-2a976c7476d9',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 68, vvmName: '14.vvm')],
  ),
  VoicevoxCharacter(
    name: '満別花丸',
    characterId: '287aa49f-e56b-4530-a469-855776c84a8d',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 69, vvmName: '14.vvm'),
      VoiceStyle(name: '元気', styleId: 70, vvmName: '14.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 71, vvmName: '14.vvm'),
      VoiceStyle(name: 'ぶりっ子', styleId: 72, vvmName: '14.vvm'),
      VoiceStyle(name: 'ボーイ', styleId: 73, vvmName: '14.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '琴詠ニア',
    characterId: '97a4af4b-086e-4efd-b125-7ae2da85e697',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 74, vvmName: '14.vvm')],
  ),
  VoicevoxCharacter(
    name: 'Voidoll',
    characterId: '0ebe2c7d-96f3-4f0e-a2e3-ae13fe27c403',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 89, vvmName: '17.vvm')],
  ),
  VoicevoxCharacter(
    name: 'ぞん子',
    characterId: '0156da66-4300-474a-a398-49eb2e8dd853',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 90, vvmName: '18.vvm'),
      VoiceStyle(name: '低血圧', styleId: 91, vvmName: '18.vvm'),
      VoiceStyle(name: '覚醒', styleId: 92, vvmName: '18.vvm'),
      VoiceStyle(name: '実況風', styleId: 93, vvmName: '18.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '中部つるぎ',
    characterId: '4614a7de-9829-465d-9791-97eb8a5f9b86',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 94, vvmName: '18.vvm'),
      VoiceStyle(name: '怒り', styleId: 95, vvmName: '18.vvm'),
      VoiceStyle(name: 'ヒソヒソ', styleId: 96, vvmName: '18.vvm'),
      VoiceStyle(name: 'おどおど', styleId: 97, vvmName: '18.vvm'),
      VoiceStyle(name: '絶望と敗北', styleId: 98, vvmName: '18.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '離途',
    characterId: '3b91e034-e028-4acb-a08d-fbdcd207ea63',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 99, vvmName: '19.vvm'),
      VoiceStyle(name: 'シリアス', styleId: 101, vvmName: '19.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '黒沢冴白',
    characterId: '0b466290-f9b6-4718-8d37-6c0c81e824ac',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 100, vvmName: '19.vvm')],
  ),
  VoicevoxCharacter(
    name: 'ユーレイちゃん',
    characterId: '462cd6b4-c088-42b0-b357-3816e24f112e',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 102, vvmName: '20.vvm'),
      VoiceStyle(name: '甘々', styleId: 103, vvmName: '20.vvm'),
      VoiceStyle(name: '哀しみ', styleId: 104, vvmName: '20.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 105, vvmName: '20.vvm'),
      VoiceStyle(name: 'ツクモちゃん', styleId: 106, vvmName: '20.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '東北ずん子',
    characterId: '80802b2d-8c75-4429-978b-515105017010',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 107, vvmName: '21.vvm')],
  ),
  VoicevoxCharacter(
    name: '東北きりたん',
    characterId: '1bd6b32b-d650-4072-bbe5-1d0ef4aaa28b',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 108, vvmName: '21.vvm')],
  ),
  VoicevoxCharacter(
    name: '東北イタコ',
    characterId: 'ab4c31a3-8769-422a-b412-708f5ae637e8',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 109, vvmName: '21.vvm')],
  ),
  VoicevoxCharacter(
    name: 'あんこもん',
    characterId: '3be49e15-34bb-48a0-9e2f-9b80c96e9905',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 113, vvmName: '22.vvm'),
      VoiceStyle(name: 'つよつよ', styleId: 114, vvmName: '22.vvm'),
      VoiceStyle(name: 'よわよわ', styleId: 115, vvmName: '22.vvm'),
      VoiceStyle(name: 'けだるげ', styleId: 116, vvmName: '22.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 117, vvmName: '23.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '夜語トバリ',
    characterId: 'd3be2066-205b-47f6-8818-1d93a9ca9cef',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 118, vvmName: '24.vvm'),
      VoiceStyle(name: '明るい', styleId: 119, vvmName: '24.vvm'),
      VoiceStyle(name: '哀しみ', styleId: 120, vvmName: '24.vvm'),
      VoiceStyle(name: '呆れ', styleId: 121, vvmName: '24.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '暁記ミタマ',
    characterId: 'aca7de06-9ff9-49a3-9f08-9d3bc19689e5',
    styles: [
      VoiceStyle(name: 'ノーマル', styleId: 122, vvmName: '24.vvm'),
      VoiceStyle(name: '怒り', styleId: 123, vvmName: '24.vvm'),
      VoiceStyle(name: '哀しみ', styleId: 124, vvmName: '24.vvm'),
      VoiceStyle(name: 'ささやき', styleId: 125, vvmName: '24.vvm'),
    ],
  ),
  VoicevoxCharacter(
    name: '里石ユカ',
    characterId: 'cc7baa71-6c74-4399-803b-b60576176a08',
    styles: [VoiceStyle(name: 'つぼみ', styleId: 126, vvmName: '24.vvm')],
  ),
  VoicevoxCharacter(
    name: 'ブイブイ・コバコ',
    characterId: '0d1745d9-ba28-4bf1-b792-3e670ee980ee',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 127, vvmName: '25.vvm')],
  ),

  // ここからVOICEVOX Nemoの話者
  VoicevoxCharacter(
    name: '女声1',
    characterId: 'abccafa5-174f-44d8-b70c-c41eebb3061c',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10005, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '女声2',
    characterId: 'a601bf4a-d986-468d-a394-345f4e1e7ae1',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10007, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '女声3',
    characterId: 'be15f40d-a95a-4fb3-b298-a59fdd727af1',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10004, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '女声4',
    characterId: '3f98f123-fa9a-4ad0-96ba-2a1bae922433',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10003, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '女声5',
    characterId: '69f71ba4-1c36-406d-a693-8091d60fa952',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10008, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '女声6',
    characterId: '3490c392-30be-44c2-8379-b77df27fa65e',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10006, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '男声1',
    characterId: '2171909e-d2d1-4bbb-aa45-442c12732665',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10001, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '男声2',
    characterId: '7ecc7a17-1465-4b22-a3b5-842a110ff55e',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10000, vvmName: 'n0.vvm')],
  ),
  VoicevoxCharacter(
    name: '男声3',
    characterId: '627b3e92-32c5-4c2f-860a-a5553d3d6662',
    styles: [VoiceStyle(name: 'ノーマル', styleId: 10002, vvmName: 'n0.vvm')],
  ),
];
