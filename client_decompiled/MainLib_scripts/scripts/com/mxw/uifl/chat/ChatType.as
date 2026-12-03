package com.mxw.uifl.chat
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.data.chat.MessagePosition;
   import flash.utils.Dictionary;
   
   public class ChatType
   {
      
      public static const ALL:String = "all";
      
      public static const SYSTEM:String = "system";
      
      public static const NEAR:String = "near";
      
      public static const UNION:String = "union";
      
      public static const TROOP:String = "troop";
      
      public static const GROUP:String = "group";
      
      public static const PERSONAL:String = "personal";
      
      public static const ZONGHE:String = "zongHe";
      
      public static const PUTONG:String = "puTong";
      
      public static const WHISPER:String = "whisper";
      
      public static const DUIWU:String = "duiWu";
      
      public static const BANGPAI:String = "bangPai";
      
      public static const PUBLIC_CHAT:String = "publicChat";
      
      public static const SPEAKER:String = "speaker";
      
      public static const NOTICE:String = "notice";
      
      public static const CHANNEL_TYPES:Array = [ZONGHE,PUTONG,WHISPER,DUIWU,BANGPAI,PUBLIC_CHAT,SPEAKER,SYSTEM,NOTICE];
      
      public static const CHANNELS:Array = [CN.ZONGHE,CN.PUTONG,CN.WHISPER,CN.DUIWU,CN.BANGPAI,CN.PUBLIC_CHAT,CN.SPEAKER,CN.SYSTEM,CN.NOTICE];
      
      public static const TAB_CHANNELS:Array = [CN.ZONGHE,CN.PUTONG,CN.WHISPER,CN.DUIWU,CN.BANGPAI,CN.PUBLIC_CHAT];
      
      public static const CHANNEL_LISTS:Array = [CN.PUTONG,CN.WHISPER,CN.DUIWU,CN.BANGPAI,CN.PUBLIC_CHAT,CN.SPEAKER];
      
      public function ChatType()
      {
         super();
      }
      
      public static function getDictionary() : Dictionary
      {
         var _loc1_:Dictionary = new Dictionary();
         _loc1_[MessagePosition.MISC] = CHANNELS[0];
         _loc1_[MessagePosition.GENERAL] = CHANNELS[1];
         _loc1_[MessagePosition.WHISPER] = CHANNELS[2];
         _loc1_[MessagePosition.PARTY] = CHANNELS[3];
         _loc1_[MessagePosition.GUILD] = CHANNELS[4];
         _loc1_[MessagePosition.WORLD] = CHANNELS[5];
         _loc1_[MessagePosition.LABA] = CHANNELS[6];
         return _loc1_;
      }
      
      public static function getDictionaryPosition() : Dictionary
      {
         var _loc1_:Dictionary = new Dictionary();
         _loc1_[ZONGHE] = MessagePosition.MISC;
         _loc1_[PUTONG] = MessagePosition.GENERAL;
         _loc1_[WHISPER] = MessagePosition.WHISPER;
         _loc1_[DUIWU] = MessagePosition.PARTY;
         _loc1_[BANGPAI] = MessagePosition.GUILD;
         _loc1_[PUBLIC_CHAT] = MessagePosition.WORLD;
         _loc1_[SPEAKER] = MessagePosition.LABA;
         return _loc1_;
      }
      
      public static function getChannelName(param1:String) : String
      {
         return CHANNELS[CHANNEL_TYPES.indexOf(param1)];
      }
      
      public static function getChannelType(param1:String) : String
      {
         return CHANNEL_TYPES[CHANNELS.indexOf(param1)];
      }
   }
}

