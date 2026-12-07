package com.mxw.uifl.base.utils
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.ProgramButton;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.filters.GradientGlowFilter;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   
   public class BaseUtil
   {
      
      public function BaseUtil()
      {
         super();
      }
      
      public static function getCNDateString(param1:int) : String
      {
         var _loc2_:Date = new Date(param1 * 1000);
         return _loc2_.getFullYear() + LangUtil.get("COMMON_NIAN") + (_loc2_.getMonth() + 1) + LangUtil.get("COMMON_YUE") + _loc2_.getDate() + LangUtil.get("COMMON_RI") + _loc2_.getHours() + LangUtil.get("COMMON_SHI") + _loc2_.getMinutes() + LangUtil.get("COMMON_FEN");
      }
      
      public static function getMCCopy(param1:MovieClip) : MovieClip
      {
         if(!param1)
         {
            return null;
         }
         var _loc2_:MovieClip = new MovieClip();
         var _loc3_:BitmapData = new BitmapData(Math.max(param1.width,1),Math.max(param1.height,1),true);
         _loc3_.fillRect(_loc3_.rect,0);
         _loc3_.draw(param1);
         var _loc4_:Bitmap = new Bitmap(_loc3_);
         _loc2_.addChild(_loc4_);
         return _loc2_;
      }
      
      public static function createMask(param1:*, param2:*, param3:int, param4:int, param5:int = 0) : Sprite
      {
         var _loc6_:Sprite = null;
         _loc6_ = new Sprite();
         var _loc7_:Shape = new Shape();
         _loc7_.graphics.beginFill(0,1);
         _loc7_.graphics.drawRect(0,0,param2.width,param2.height + param5);
         _loc7_.graphics.endFill();
         _loc6_.addChild(_loc7_);
         _loc6_.x = param3;
         _loc6_.y = param4;
         param1.addChild(_loc6_);
         param2.mask = _loc6_;
         return _loc6_;
      }
      
      public static function getLocalPath() : String
      {
         return "UISwf_Text_";
      }
      
      public static function getTextHeightByBr(param1:String, param2:int, param3:int = 12, param4:Boolean = false) : int
      {
         var _loc5_:int = 0;
         var _loc6_:Array = null;
         var _loc7_:String = null;
         if(param1 != "" && param1 != null)
         {
            _loc6_ = param1.split("<br/>");
            for each(_loc7_ in _loc6_)
            {
               _loc5_ += getTextHeight(_loc7_,param2,param3,param4);
            }
            return _loc5_;
         }
         return 0;
      }
      
      public static function getDictionaryLength(param1:Dictionary) : int
      {
         var _loc2_:int = 0;
         var _loc3_:* = undefined;
         for(_loc3_ in param1)
         {
            _loc2_++;
         }
         return _loc2_;
      }
      
      public static function isNumber(param1:*) : Boolean
      {
         return typeof param1 == "number" || param1 is Number;
      }
      
      public static function getDateString(param1:int) : String
      {
         var _loc2_:Date = new Date(param1);
         return _loc2_.getFullYear() + "-" + (_loc2_.getMonth() + 1) + "-" + _loc2_.getDate() + " " + _loc2_.getHours() + ":" + _loc2_.getMinutes();
      }
      
      public static function getConditionString(param1:Number, param2:Number, param3:String = "#00ff00", param4:String = "#ff0000") : String
      {
         var _loc5_:String = param1 > param2 ? param4 : param3;
         return "<font color=\'" + _loc5_ + "\'>" + param1 + "</font>";
      }
      
      public static function getGlowFilter(param1:uint = 0, param2:Number = 2, param3:Number = 2) : Array
      {
         return [new GlowFilter(param1,1,param2,param3,10,1,false,false)];
      }
      
      public static function getOrigin(param1:int, param2:int, param3:int, param4:int) : Point
      {
         var _loc5_:int = (param1 - param3) / 2;
         var _loc6_:int = (param2 - param4) / 2;
         return new Point(_loc5_,_loc6_);
      }
      
      public static function removeAllChild(param1:Sprite) : void
      {
         var _loc2_:DisplayObject = null;
         if(param1)
         {
            while(param1.numChildren > 0)
            {
               _loc2_ = param1.getChildAt(0);
               param1.removeChild(_loc2_);
               _loc2_ = null;
            }
         }
      }
      
      public static function formatNumber(param1:Number) : String
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:* = 0;
         var _loc2_:String = param1.toString();
         if(param1 > 999)
         {
            _loc3_ = param1.toString().split("").reverse();
            _loc5_ = _loc4_ = int(_loc3_.length);
            while(_loc5_ > 0)
            {
               if(_loc5_ % 3 == 0 && _loc5_ != _loc4_)
               {
                  _loc3_.splice(_loc5_,0,",");
               }
               _loc5_--;
            }
            _loc2_ = _loc3_.reverse().join("");
         }
         return _loc2_;
      }
      
      public static function getTextWidth(param1:String) : int
      {
         var _loc2_:TextField = null;
         if(param1 != "" && param1 != null)
         {
            _loc2_ = new TextField();
            _loc2_.autoSize = TextFieldAutoSize.LEFT;
            _loc2_.htmlText = param1;
            return _loc2_.width;
         }
         return 0;
      }
      
      public static function removeFirstAndEndBr(param1:String) : String
      {
         var _loc2_:String = "<br/>";
         if(param1.substr(0,5) == _loc2_)
         {
            param1 = param1.substr(5);
         }
         if(param1.substr(-5,5) == _loc2_)
         {
            param1 = param1.substr(0,param1.length - 5);
         }
         return param1;
      }
      
      public static function getButton(param1:String, param2:Function = null, param3:Class = null) : MButton3
      {
         var _loc4_:MButton3 = null;
         if(param3 == null)
         {
            _loc4_ = new MButtonF();
         }
         else
         {
            _loc4_ = new param3();
         }
         _loc4_.isScale9Grid = true;
         _loc4_.text = param1;
         if(param2 != null)
         {
            _loc4_.addEventListener(MouseEvent.CLICK,param2);
         }
         return _loc4_;
      }
      
      public static function getTextHeight(param1:String, param2:int, param3:int = 12, param4:Boolean = false) : int
      {
         var _loc5_:TextFormat = null;
         var _loc6_:TextField = null;
         var _loc7_:int = 0;
         if(param1 != "" && param1 != null)
         {
            _loc5_ = new TextFormat();
            _loc5_.size = param3;
            _loc6_ = new TextField();
            _loc6_.autoSize = TextFieldAutoSize.LEFT;
            _loc6_.setTextFormat(_loc5_);
            _loc6_.defaultTextFormat = _loc5_;
            _loc6_.multiline = false;
            _loc6_.wordWrap = false;
            _loc6_.htmlText = param1;
            _loc7_ = param4 ? int(param3 + 3) : param3;
            return Math.ceil(_loc6_.width / param2) * (_loc7_ + 2) + 1 + 2;
         }
         return 0;
      }
      
      public static function getTextInput2(param1:uint = 16777215, param2:String = "", param3:String = "center", param4:Boolean = true) : MTextInput2
      {
         var _loc5_:MTextInput2 = new MTextInput2();
         _loc5_.hasGlow = param4;
         _loc5_.color = param1;
         _loc5_.align = param3;
         _loc5_.text = param2;
         return _loc5_;
      }
      
      public static function getFormItem(param1:String, param2:Array, param3:Array, param4:Boolean = true) : FormItem2
      {
         var _loc5_:FormItem2 = new FormItem2(param4);
         _loc5_.titleColor = param2[0];
         _loc5_.contentColor = param2[1];
         _loc5_.setTitleAndContentSize(param3[0],param3[1]);
         _loc5_.title = param1;
         return _loc5_;
      }
      
      public static function setAsCommonFont(param1:TextField) : void
      {
         var tf:TextField = param1;
         setTimeout(function():void
         {
            var _loc1_:TextFormat = new TextFormat();
            _loc1_.font = LangUtil.get("COMMON_FONT");
            tf.setTextFormat(_loc1_);
         },10);
      }
      
      public static function getMonthAndDayString(param1:int) : String
      {
         var _loc2_:Date = new Date(param1);
         return _loc2_.getMonth() + 1 + LangUtil.get("COMMON_YUE") + _loc2_.getDate() + LangUtil.get("COMMON_RI");
      }
      
      public static function getLeftTime(param1:Number) : Number
      {
         var _loc2_:Number = getTimer();
         return param1 - (_loc2_ - API.dataCenter.gameStartTime) / 1000 - API.dataCenter.systemTime;
      }
      
      public static function getImageText(param1:String) : DisplayObject
      {
         var _loc2_:String = getLocalPath() + param1;
         return new UISwfMovieClipAgent(_loc2_,true).mcIgnoreLoading;
      }
      
      public static function replaceURL(param1:String) : String
      {
         var _loc2_:String = null;
         var _loc3_:String = "<herf_begin>";
         var _loc4_:RegExp = /<herf_begin>/gim;
         var _loc5_:RegExp = /<herf_end,.*?>/gim;
         var _loc6_:int = param1.search(_loc4_);
         var _loc7_:int = param1.search(_loc5_);
         if(_loc6_ == -1 || _loc7_ == -1)
         {
            return param1;
         }
         return param1.substring(_loc6_ + _loc3_.length,_loc7_);
      }
      
      public static function getLabel2(param1:String, param2:Number, param3:uint = 16773120) : MLabel
      {
         var _loc4_:MLabel = null;
         _loc4_ = new MGlowLabel();
         _loc4_.adjustContent = false;
         _loc4_.textField.y = 0;
         _loc4_.setSize(param2,20);
         _loc4_.color = param3;
         _loc4_.text = param1;
         return _loc4_;
      }
      
      public static function fitrateURLString(param1:String) : String
      {
         var _loc2_:String = param1;
         var _loc3_:RegExp = /<herf_begin>.*?<herf_end,.*?>/gim;
         var _loc4_:Array = _loc2_.match(_loc3_);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc2_ = _loc2_.replace(_loc4_[_loc5_],replaceURL(_loc4_[_loc5_]));
            _loc5_++;
         }
         return _loc2_;
      }
      
      public static function getLeftTimeText(param1:Number) : String
      {
         param1 /= 1000;
         var _loc2_:String = LangUtil.get("COMMON_LEFT_TIME");
         var _loc3_:int = Math.floor(param1 / (24 * 60 * 60));
         param1 -= _loc3_ * (24 * 60 * 60);
         var _loc4_:int = Math.floor(param1 / (60 * 60));
         param1 -= _loc4_ * (60 * 60);
         var _loc5_:int = Math.floor(param1 / 60);
         param1 -= _loc5_ * 60;
         var _loc6_:int = param1;
         if(_loc3_ > 0)
         {
            _loc2_ += _loc3_ + LangUtil.get("COMMON_TIAN");
         }
         return _loc2_ + (_loc4_ + LangUtil.get("BIGUAN_WINDOW_HOUR") + _loc5_ + LangUtil.get("COMMON_FEN") + _loc6_ + LangUtil.get("COMMON_MIAO"));
      }
      
      public static function getTimeOutTime(param1:int) : String
      {
         var _loc2_:String = "";
         var _loc3_:int = Math.floor(param1 / (24 * 60 * 60));
         param1 -= _loc3_ * (24 * 60 * 60);
         var _loc4_:int = Math.floor(param1 / (60 * 60));
         param1 -= _loc4_ * (60 * 60);
         var _loc5_:int = Math.floor(param1 / 60);
         param1 -= _loc5_ * 60;
         var _loc6_:int = param1;
         if(_loc3_ > 0)
         {
            _loc2_ += _loc3_ + LangUtil.get("COMMON_TIAN");
         }
         return _loc2_ + (_loc4_ + LangUtil.get("BIGUAN_WINDOW_HOUR") + _loc5_ + LangUtil.get("COMMON_FEN") + _loc6_ + LangUtil.get("COMMON_MIAO"));
      }
      
      public static function formatArr(param1:Array) : Array
      {
         var _loc3_:uint = 0;
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            _loc2_.push(_loc3_ / 10000 + LangUtil.get("COMMON_WAN"));
         }
         return _loc2_;
      }
      
      public static function formatStr(param1:String) : String
      {
         var _loc2_:RegExp = /\\r/g;
         var _loc3_:RegExp = /\r/g;
         var _loc4_:RegExp = /\\n/g;
         var _loc5_:RegExp = /\n/g;
         if(param1 != null)
         {
            param1 = param1.replace(_loc2_,"");
            param1 = param1.replace(_loc3_,"");
            param1 = param1.replace(_loc4_,"<br/>");
            return param1.replace(_loc5_,"<br/>");
         }
         return "";
      }
      
      public static function getTimeString(param1:int, param2:Boolean = true) : String
      {
         var _loc6_:int = 0;
         var _loc3_:int = param1 / 60;
         _loc3_ = _loc3_ < 1 ? 1 : _loc3_;
         var _loc4_:int = _loc3_ / 60;
         var _loc5_:String = "";
         if(_loc3_ < 60)
         {
            _loc5_ += _loc3_ + LangUtil.get("COMMON_FEN");
         }
         else
         {
            _loc5_ += _loc4_ + LangUtil.get("BIGUAN_WINDOW_HOUR");
            _loc3_ %= 60;
            if(_loc3_ > 0)
            {
               _loc5_ += _loc3_ + LangUtil.get("COMMON_FEN");
            }
         }
         if(param2)
         {
            if(param1 < 60)
            {
               _loc5_ = param1 + LangUtil.get("COMMON_MIAO");
            }
            else
            {
               _loc6_ = param1 % 60;
               _loc5_ += _loc6_ + LangUtil.get("COMMON_MIAO");
            }
         }
         return _loc5_;
      }
      
      public static function getButtonBySkin(param1:String) : MButton3
      {
         var _loc2_:ProgramButton = new ProgramButton();
         _loc2_.style = {"upSkin":getLocalPath() + param1};
         return _loc2_;
      }
      
      public static function getLabel(param1:String, param2:uint = 16777215, param3:Boolean = false, param4:Boolean = true) : MLabel
      {
         var _loc5_:MLabel = null;
         if(param4)
         {
            _loc5_ = new MGlowLabel();
         }
         else
         {
            _loc5_ = new MLabel();
         }
         _loc5_.color = param2;
         if(param3)
         {
            _loc5_.htmlText = param1;
         }
         else
         {
            _loc5_.text = param1;
         }
         return _loc5_;
      }
      
      public static function getLightFilter(param1:uint = 16777215) : Array
      {
         return [new GradientGlowFilter(0,0,[param1,param1],[0,0.2],[128,255],5,5,1,1,"full",false)];
      }
   }
}

