package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.Style;
   import com.mxw.data.attribute.SubAttrType;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MToolTipKunChong extends MToolTipItem
   {
      
      public function MToolTipKunChong()
      {
         super();
      }
      
      public static function createKunChongTip(param1:Object, param2:Object) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         if(param1)
         {
            _loc4_ = createKunChongTipSprite(param1);
            _loc3_.addChild(_loc4_);
         }
         var _loc5_:int = _loc4_.width;
         var _loc6_:int = _loc4_.height;
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,_loc5_,_loc6_);
         _loc3_.graphics.endFill();
         return _loc3_;
      }
      
      private static function createStarSprite(param1:int, param2:Boolean = false) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc6_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         param1 = param2 ? 10 : param1;
         var _loc5_:int = 0;
         while(_loc5_ < param1)
         {
            if(_loc5_ < 10)
            {
               _loc4_ = new StarLevelIconF();
            }
            else
            {
               _loc4_ = new BlueDiamondIconF();
            }
            _loc4_.x = int(_loc5_ % 10) * _loc4_.width;
            _loc4_.y = int(_loc5_ / 10) * 18;
            _loc3_.addChild(_loc4_);
            _loc5_++;
         }
         if(param2)
         {
            _loc6_ = new BlueDiamondIconF();
            _loc6_.x = _loc3_.width;
            _loc6_.y = 2;
            _loc3_.addChild(_loc6_);
         }
         return _loc3_;
      }
      
      public static function createKunChongTipSprite(param1:Object) : Sprite
      {
         var _loc2_:Sprite = null;
         var _loc3_:int = 0;
         var _loc5_:TextFormat = null;
         var _loc7_:TextField = null;
         var _loc8_:MovieClip = null;
         var _loc9_:Sprite = null;
         var _loc10_:* = null;
         var _loc17_:TextField = null;
         var _loc18_:Sprite = null;
         var _loc19_:Sprite = null;
         var _loc20_:TextField = null;
         var _loc21_:Sprite = null;
         var _loc22_:TextField = null;
         var _loc23_:Sprite = null;
         var _loc24_:String = null;
         var _loc25_:int = 0;
         var _loc26_:Sprite = null;
         var _loc27_:MovieClip = null;
         _loc2_ = new ToolTip_background();
         _loc3_ = PADDING;
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.leading = 4;
         _loc5_ = new TextFormat();
         _loc5_.align = TextFormatAlign.CENTER;
         _loc5_.color = EqpData.APTITUDE_COLORS[param1.aptitude];
         _loc5_.size = 14;
         _loc5_.bold = true;
         var _loc6_:TextField = new TextField();
         _loc6_.width = MAX_WIDTH;
         _loc6_.height = 20;
         _loc6_.x = PADDING;
         _loc6_.y = _loc3_;
         _loc6_.setTextFormat(_loc5_);
         _loc6_.defaultTextFormat = _loc5_;
         _loc6_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'14\'>" + (param1.name ? param1.name : "") + "</font>";
         _loc3_ += _loc6_.height;
         _loc2_.addChild(_loc6_);
         _loc7_ = new TextField();
         _loc7_.setTextFormat(_loc4_);
         _loc7_.defaultTextFormat = _loc4_;
         _loc7_.textColor = 16777215;
         _loc7_.multiline = true;
         _loc7_.wordWrap = true;
         _loc7_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + param1.baseInfo + "</font>";
         _loc7_.width = MAX_WIDTH;
         _loc7_.x = PADDING;
         _loc7_.y = _loc3_ + 5;
         _loc7_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_ += 5 + _loc7_.height;
         _loc2_.addChild(_loc7_);
         _loc8_ = PicTool.getItemPic(param1.id);
         if(_loc8_)
         {
            _loc18_ = new MGrid_background();
            _loc18_.x = 170;
            _loc18_.y = _loc7_.y + (_loc7_.height - _loc18_.height >> 1);
            _loc18_.addChild(_loc8_);
            _loc8_.x = _loc18_.width - _loc8_.height >> 1;
            _loc8_.y = _loc18_.height - _loc8_.height >> 1;
            _loc26_ = EquipAptitudeUtil.createAptitudeIconByItem(param1);
            if(_loc26_)
            {
               _loc26_.x = _loc26_.y = -3;
               _loc26_.mouseChildren = _loc26_.mouseEnabled = false;
               _loc8_.addChild(_loc26_);
            }
            _loc27_ = EquipAptitudeUtil.createEquipAnimationByItem(param1);
            if(_loc27_)
            {
               _loc27_.x = _loc27_.y = 1;
               _loc27_.mouseChildren = _loc27_.mouseEnabled = false;
               _loc8_.addChild(_loc27_);
            }
            if(param1.crashTime > 0)
            {
               _loc19_ = BaseUtil.getImageText(CN.PET_EQPBROKENF) as Sprite;
               _loc18_.addChild(_loc19_);
            }
            _loc2_.addChild(_loc18_);
         }
         if(Boolean(param1.desc) && param1.desc != "")
         {
            if(String(param1.desc).substr(0,5) == "<br/>")
            {
               param1.desc = param1.desc.substr(5);
            }
            _loc20_ = new TextField();
            _loc20_.setTextFormat(_loc4_);
            _loc20_.defaultTextFormat = _loc4_;
            _loc20_.textColor = 16777215;
            _loc20_.multiline = true;
            _loc20_.wordWrap = true;
            _loc20_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + param1.desc + "</font>";
            _loc20_.width = MAX_WIDTH;
            _loc20_.x = PADDING;
            _loc20_.y = _loc3_;
            _loc20_.autoSize = TextFieldAutoSize.LEFT;
            _loc3_ += _loc20_.height;
            _loc2_.addChild(_loc20_);
         }
         _loc9_ = new LineHPicF();
         _loc9_.width = MAX_WIDTH;
         _loc9_.x = PADDING;
         _loc9_.y = _loc3_ + 5;
         _loc3_ += 5 + _loc9_.height;
         _loc2_.addChild(_loc9_);
         _loc10_ = "";
         var _loc11_:String = CN.MTOOTIP_MAX_ENDURE;
         _loc10_ += setTextColor(CN.MTOOTIP_ENDURE + _loc11_,16777215);
         var _loc12_:uint = uint(param1.strengthLevel == 0 ? 16777215 : 16751126);
         var _loc13_:String = "<br/>" + CN.MTOOTIP_STRENGH_LEVEL + param1.strengthLevel;
         if(param1.strengthLevel >= 25)
         {
            _loc13_ += CN.MTOOTIP_MANXING;
         }
         _loc10_ += setTextColor(_loc13_,_loc12_);
         if(param1.strengthLevel > 0)
         {
            _loc21_ = createStarSprite(param1.strengthLevel,false);
            _loc21_.x = 22;
            _loc21_.y = _loc3_ + 38;
            _loc10_ += "<br/>";
            if(param1.strengthLevel > 10)
            {
               _loc10_ += "<br/>";
               _loc21_.y = _loc3_ + 38;
            }
            _loc2_.addChild(_loc21_);
         }
         if(param1.baseAttrValue > 0)
         {
            _loc10_ += setTextColor("<br/>" + CN.MTOOTIP_BASS_ARRT + "<br/>",16751126);
         }
         if(param1.baseAttrType != -1 && param1.baseAttrType != SubAttrType.MONEY && param1.baseAttrValue > 0)
         {
            _loc10_ += setTextColor("　" + getBaseAttrName(param1.baseAttrType) + "　+" + param1.baseAttrValue,16777215);
         }
         if(param1.strengthValue > 0)
         {
            _loc10_ += setTextColor(CN.MTOOTIP_STRENGH + param1.strengthValue,4059383);
         }
         var _loc14_:TextField = new TextField();
         _loc14_.setTextFormat(_loc4_);
         _loc14_.defaultTextFormat = _loc4_;
         _loc14_.multiline = true;
         _loc14_.wordWrap = true;
         _loc14_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + _loc10_ + "</font>";
         _loc14_.width = MAX_WIDTH;
         _loc14_.x = PADDING;
         _loc14_.y = _loc3_ + 5;
         _loc14_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_ += 5 + _loc14_.height;
         _loc2_.addChild(_loc14_);
         if(param1.strengthLevel > 0)
         {
            _loc22_ = new TextField();
            _loc22_.autoSize = TextFieldAutoSize.LEFT;
            _loc22_.htmlText = _loc13_;
            _loc23_ = new BlueDiamondIconF();
            _loc23_.x = PADDING + _loc22_.width;
            _loc23_.y = _loc14_.y + 19 - 1;
            _loc23_.filters = param1.strengthLevel >= 10 ? null : Style.getDisableFilter();
            _loc2_.addChild(_loc23_);
         }
         var _loc15_:String = "";
         if(API && API.ui && Boolean(API.ui.content) && Boolean(API.ui.content.shopWindow) && Boolean(API.ui.content.contains(API.ui.content.shopWindow)))
         {
            _loc24_ = "";
            if(!param1.isBuyPrice)
            {
               param1.count = param1.count <= 0 ? 1 : param1.count;
               _loc25_ = Math.floor(param1.price * param1.count / 3);
               if(_loc25_ == 0 && param1.price > 0)
               {
                  _loc25_ = 1;
               }
               _loc24_ = CN.MTOOTIP_SALE_TOTAL_PRICE + _loc25_;
            }
            else
            {
               _loc24_ = CN.MTOOTIP_BUY_TOTAL_PRICE + param1.price;
            }
            _loc15_ += setTextColor(_loc24_,65280) + "<br/>";
         }
         _loc15_ += setTextColor(param1.canTrade ? CN.MTOOTIP_NOT_CANTRADE : CN.MTOOTIP_CANTRADE,9349336);
         var _loc16_:TextFormat = new TextFormat();
         _loc16_.align = TextFormatAlign.CENTER;
         _loc16_.leading = 4;
         _loc17_ = new TextField();
         _loc17_.setTextFormat(_loc16_);
         _loc17_.defaultTextFormat = _loc16_;
         _loc17_.width = MAX_WIDTH;
         _loc17_.multiline = true;
         _loc17_.x = PADDING;
         _loc17_.y = _loc3_ + 5;
         _loc17_.htmlText = _loc15_;
         _loc17_.autoSize = TextFieldAutoSize.CENTER;
         _loc3_ += 5 + _loc17_.height;
         _loc2_.addChild(_loc17_);
         _loc2_.width = MAX_WIDTH + PADDING * 2 - 3;
         _loc2_.height = _loc3_ + PADDING;
         return _loc2_;
      }
   }
}

