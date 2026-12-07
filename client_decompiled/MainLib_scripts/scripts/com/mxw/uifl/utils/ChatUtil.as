package com.mxw.uifl.utils
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.CharType;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.chat.ChatType;
   import flash.text.TextField;
   
   public class ChatUtil
   {
      
      private static var replaceFaceCount:int;
      
      public static const DEFAULT_SHOW_CHAT_COUNT:int = 30;
      
      public static const INPUT_MAX_CHARS:int = 100;
      
      public static const INSERT_FACE_MAX_COUNT:int = 5;
      
      public static const FACE_COUNT:int = 36;
      
      public static const CHANNEL_COLORS:Array = [14735765,16777215,14315734,8900331,51543,16766720,14766596];
      
      public static const CHARACTOR_COLOR:uint = 11591910;
      
      public static const CLICK_CHAR_POPUPMENU_ITEMS:Array = [CN.POPUP_FRIEND,CN.POPUP_BLACK2,CN.POPUP_PRIVATE,CN.POPUP_TEAM,CN.POPUP_QUERY,CN.USER_INFO_BTN_TRADE_INVITE,CN.POPUP_JIAZU,CN.SELECT_TANWEI,CN.SEND_QIUHUN];
      
      public static const EVENT_PLAYER:String = "player";
      
      public static const EVENT_ITEM:String = "item";
      
      public static const URL:String = "url";
      
      private static var r2RegExp:RegExp = /\r/g;
      
      private static var n2RegExp:RegExp = /\n/g;
      
      private static var patternHTML:RegExp = /<(.*?)>/gi;
      
      private static var patternDot:RegExp = /　/;
      
      public static var facePattern:RegExp = /\[f(\d{1,2})]/gim;
      
      private static var charmChatPattern:RegExp = /^\[\[CHARM:([0-9A-Fa-f#]+)\|([0-9A-Fa-f#]+)\|([0-9A-Fa-f#]+)\|(.*?)\]\]/;
      
      public function ChatUtil()
      {
         super();
      }
      
      public static function getCNDateString(param1:int) : String
      {
         var _loc2_:Date = new Date(param1 * 1000);
         return _loc2_.getMonth() + 1 + LangUtil.get("COMMON_YUE") + _loc2_.getDate() + LangUtil.get("COMMON_RI") + _loc2_.getHours() + LangUtil.get("COMMON_SHI") + _loc2_.getMinutes() + LangUtil.get("COMMON_FEN");
      }
      
      private static function getWZData() : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc1_:Array = [];
         _loc2_ = ImgUtil.getImg(ImgType.Etc,"ForbiddenNameS");
         for(_loc4_ in _loc2_)
         {
            _loc3_ = ObjectAccessor.getFromObject(_loc2_,_loc4_);
            _loc1_.push(_loc3_);
         }
         return _loc1_;
      }
      
      public static function replaceForbiddenName(param1:String) : Boolean
      {
         var _loc3_:int = 0;
         var _loc4_:RegExp = null;
         var _loc5_:int = 0;
         var _loc2_:Array = getWZData();
         _loc3_ = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc4_ = new RegExp(_loc2_[_loc3_],"g");
            _loc5_ = param1.search(_loc4_);
            if(_loc5_ != -1)
            {
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public static function formatMessagePeiou(param1:String, param2:int, param3:int) : String
      {
         var _loc4_:String = "";
         var _loc5_:String = param3 == API.dataCenter.stats.id ? LangUtil.get("CHATUTIL_NINSHUO") : LangUtil.get("CHATUTIL_TASHUO");
         var _loc6_:uint = param3 == API.dataCenter.stats.id ? UIConfig.UI_BLUE : UIConfig.UI_GREEN;
         return _loc4_ + ("<font color=\"#" + _loc6_.toString(16) + "\">【" + getCNDateString(param2) + "】" + _loc5_ + "</font><font color=\"#ffffff\">" + param1 + "</font>");
      }
      
      public static function formatMessage(param1:int, param2:String, param3:String, param4:String, param5:String, param6:Boolean, param7:String, param8:* = null, param9:int = 0) : String
      {
         var _loc12_:Object = parseCharmChatStyle(param2,param4);
         var _loc13_:Object = null;
         var _loc14_:uint = 0;
         var _loc10_:String = "";
         var _loc11_:* = "『" + param3 + "』";
         var _loc15_:uint = CHARACTOR_COLOR;
         var _loc16_:uint = uint(CHANNEL_COLORS[ChatType.CHANNEL_TYPES.indexOf(param2)]);
         var _loc17_:Boolean = false;
         if(Boolean(_loc12_) && _loc12_.hasOwnProperty("text"))
         {
            param4 = _loc12_.text;
         }
         if(Boolean(_loc12_) && _loc12_.hasOwnProperty("nameColor"))
         {
            _loc15_ = uint(_loc12_.nameColor);
         }
         if(Boolean(_loc12_) && _loc12_.hasOwnProperty("textColor"))
         {
            _loc16_ = uint(_loc12_.textColor);
         }
         if(Boolean(_loc12_) && _loc12_.hasOwnProperty("forceShowName"))
         {
            _loc17_ = Boolean(_loc12_.forceShowName);
         }
         switch(param9)
         {
            case CharType.CHAR_TYPE_1:
               _loc10_ += "<font color=\"#ffff00\">" + CharType.NameAry[param9] + "</font>";
               break;
            case CharType.CHAR_TYPE_2:
               _loc10_ += "<font color=\"#ffff00\">" + CharType.NameAry[param9] + "</font>";
               break;
            case CharType.CHAR_TYPE_3:
               _loc10_ += "<font color=\"#ffff00\">" + CharType.NameAry[param9] + "</font>";
         }
         if(API.waiGuaHandler.hasWaSaiStr(param4))
         {
            param4 = API.waiGuaHandler.replaceWaSaiStr(param4);
         }
         else
         {
            param4 = StringTool.replaceForbiddenName(param4,param8);
         }
         if(param6 && param2 == ChatType.WHISPER)
         {
            if(param2 == ChatType.WHISPER)
            {
               _loc10_ += "<font color=\"#ffffff\">" + CN.CHAT_UIIL_NIDUI + setFontColor("<a href=\"event:" + EVENT_PLAYER + "|" + param7 + "\"><u>" + param7 + "</u></a>",CHARACTOR_COLOR) + CN.CHAT_UIIL_SAY + "</font>";
            }
         }
         else if(param6 && !_loc17_)
         {
            _loc10_ += setFontColor(CN.CHAT_UIIL_YOU_SAY,16777215);
         }
         else
         {
            if(Boolean(_loc12_) && _loc12_.hasOwnProperty("prefixText"))
            {
               _loc10_ += setFontColor(_loc12_.prefixText,uint(_loc12_.prefixColor));
            }
            _loc10_ += setFontColor("<a href=\"event:" + EVENT_PLAYER + "|" + param5 + "\"><u>" + param5 + "</u></a>",_loc15_);
            if(param6 && _loc17_)
            {
               _loc10_ += setFontColor("(自己)",16777215);
            }
            if(param2 == ChatType.WHISPER)
            {
               _loc10_ += "<font color=\"#ffffff\">" + CN.COMMON_MUTUAL + setFontColor(CN.CHAT_UIIL_YOU_SAY,16777215) + "</font>";
            }
            else
            {
               _loc10_ += setFontColor(CN.CHAT_UIIL_SAY,16777215);
            }
         }
         var _loc18_:Array = param8 as Array;
         for each(_loc13_ in _loc18_)
         {
            if(param4.indexOf(_loc13_.name) != -1)
            {
               _loc14_ = _loc13_.hasOwnProperty("aptitude") ? uint(EqpData.APTITUDE_COLORS[_loc13_.aptitude]) : 16777215;
               if(_loc13_.hasOwnProperty("mythForgeCount") && int(_loc13_.mythForgeCount) > 0 || _loc13_.hasOwnProperty("mythSkillId") && int(_loc13_.mythSkillId) > 0 || _loc13_.hasOwnProperty("mythWuxing") && int(_loc13_.mythWuxing) > 0)
               {
                  param4 = param4.replace(_loc13_.name,"<a href=\"event:" + ChatUtil.EVENT_ITEM + "|" + param1 + "|" + _loc13_.id + "|" + _loc13_.position + "\">" + ItemFactory.getItemNameHtml(_loc13_) + "</a>");
               }
               else
               {
                  param4 = param4.replace(_loc13_.name,setFontColor("<a href=\"event:" + ChatUtil.EVENT_ITEM + "|" + param1 + "|" + _loc13_.id + "|" + _loc13_.position + "\">" + _loc13_.name + "</a>",_loc14_));
               }
            }
         }
         _loc11_ = setFontColor(_loc11_,CHANNEL_COLORS[ChatType.CHANNEL_TYPES.indexOf(param2)]);
         if(Boolean(_loc12_) && _loc12_.hasOwnProperty("textColor"))
         {
            param4 = setFontColor("：",16777215) + setFontColor(param4,_loc16_);
         }
         else
         {
            switch(param9)
            {
               case CharType.CHAR_TYPE_1:
               case CharType.CHAR_TYPE_2:
                  param4 = setFontColor("：" + param4,10371248);
                  break;
               default:
                  param4 = setFontColor("：" + param4,_loc16_);
            }
         }
         return "<textformat leading=\"8\">" + (_loc11_ + _loc10_ + param4) + "</textformat>";
      }
      
      public static function filterStr(param1:String, param2:Array = null) : String
      {
         param1 = CN.trim(param1);
         param1 = param1.replace(r2RegExp,"");
         param1 = param1.replace(n2RegExp,"");
         param1 = param1.replace(patternHTML,"");
         param1 = param1.replace(patternDot,"");
         param1 = StringTool.replaceForbiddenName(param1,param2);
         param1 = param1.replace(facePattern,replaceFace);
         replaceFaceCount = 0;
         return param1;
      }
      
      public static function insertString(param1:String, param2:TextField) : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(param2.selectionBeginIndex == param2.selectionEndIndex)
         {
            _loc3_ = param2.text.substring(0,param2.selectionBeginIndex);
            _loc4_ = param2.text.substring(param2.selectionEndIndex,param2.text.length);
            _loc3_ += param1;
            param2.setSelection(_loc3_.length,_loc3_.length);
            _loc3_ += _loc4_;
            param2.text = _loc3_;
         }
         else
         {
            param2.text = param1;
         }
         param2.setSelection(param2.text.length,param2.text.length);
      }
      
      private static function replaceFace() : String
      {
         if(arguments[1] > 0 && arguments[1] <= FACE_COUNT)
         {
            var _loc3_:int = int(replaceFaceCount + 1);
            replaceFaceCount = _loc3_;
            if(replaceFaceCount <= INSERT_FACE_MAX_COUNT)
            {
               return "[f" + arguments[1] + "]";
            }
            return "";
         }
         return "[f" + arguments[1] + "]";
      }
      
      public static function getClickCharPopupMenuItems() : Array
      {
         if(API.dataCenter.canInviteTroop())
         {
            return CLICK_CHAR_POPUPMENU_ITEMS;
         }
         var _loc1_:Array = [];
         _loc1_.push(CLICK_CHAR_POPUPMENU_ITEMS[0]);
         _loc1_.push(CLICK_CHAR_POPUPMENU_ITEMS[1]);
         return _loc1_;
      }
      
      private static function setFontColor(param1:String, param2:uint) : String
      {
         return "<font color=\"#" + param2.toString(16) + "\">" + param1 + "</font>";
      }
      
      private static function parseCharmChatStyle(param1:String, param2:String) : Object
      {
         var _loc3_:Array = null;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         var _loc6_:Object = null;
         if(param1 != ChatType.PUBLIC_CHAT && param1 != ChatType.SPEAKER)
         {
            return null;
         }
         if(param2 == null || param2 == "")
         {
            return null;
         }
         _loc3_ = charmChatPattern.exec(param2);
         if(!_loc3_ || _loc3_.length < 5)
         {
            return null;
         }
         _loc4_ = normalizeCharmColor(_loc3_[1]);
         _loc5_ = normalizeCharmColor(_loc3_[2]);
         _loc6_ = {
            "prefixColor":_loc4_,
            "nameColor":_loc5_,
            "textColor":normalizeCharmColor(_loc3_[3]),
            "prefixText":normalizeCharmPrefixText(decodeURIComponent(_loc3_[4])),
            "forceShowName":true
         };
         _loc6_.text = param2.replace(charmChatPattern,"");
         if(_loc6_.prefixColor == 0 && _loc3_[1] != "000000" && _loc3_[1] != "#000000")
         {
            _loc6_.prefixColor = CHANNEL_COLORS[ChatType.CHANNEL_TYPES.indexOf(param1)];
         }
         return _loc6_;
      }
      
      private static function normalizeCharmColor(param1:String) : uint
      {
         var _loc2_:String = null;
         if(param1 == null)
         {
            return 0;
         }
         _loc2_ = param1;
         if(_loc2_.indexOf("#") == 0)
         {
            _loc2_ = _loc2_.substr(1);
         }
         return uint("0x" + _loc2_);
      }
      
      private static function normalizeCharmPrefixText(param1:String) : String
      {
         if(param1 == null || param1 == "")
         {
            return "";
         }
         return param1.replace(/ /g,"&#160;");
      }
   }
}

