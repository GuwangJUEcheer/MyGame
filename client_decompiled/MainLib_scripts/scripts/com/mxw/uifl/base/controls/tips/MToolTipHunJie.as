package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MToolTipHunJie extends MToolTipItem
   {
      
      public function MToolTipHunJie()
      {
         super();
      }
      
      public static function createHunJieTip(param1:Object, param2:Object) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         if(param1)
         {
            _loc4_ = createHenjieTipSprite(param1);
            _loc3_.addChild(_loc4_);
         }
         if(param2)
         {
            param2.name += CN.EQUIPMENT_ALREADY;
            _loc5_ = createHenjieTipSprite(param2);
            _loc5_.x = _loc4_.width;
         }
         var _loc6_:* = int(_loc4_.width);
         var _loc7_:int = _loc4_.height;
         if(_loc5_)
         {
            _loc6_ <<= 1;
            _loc3_.addChild(_loc5_);
            if(_loc5_.height > _loc4_.height)
            {
               _loc7_ = _loc5_.height;
            }
         }
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,_loc6_,_loc7_);
         _loc3_.graphics.endFill();
         return _loc3_;
      }
      
      public static function createHenjieTipSprite(param1:Object) : Sprite
      {
         var _loc3_:int = 0;
         var _loc6_:TextField = null;
         var _loc7_:TextField = null;
         var _loc9_:Sprite = null;
         var _loc16_:Sprite = null;
         var _loc17_:TextField = null;
         var _loc18_:String = null;
         var _loc19_:int = 0;
         var _loc20_:Object = null;
         var _loc21_:Object = null;
         var _loc2_:Sprite = new ToolTip_background();
         _loc3_ = PADDING;
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.leading = 4;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.align = TextFormatAlign.CENTER;
         _loc5_.color = 16733336;
         _loc5_.size = 14;
         _loc5_.bold = true;
         _loc6_ = new TextField();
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
         var _loc8_:MovieClip = PicTool.getItemPic(param1.id,PicTool.ICON);
         if(_loc8_)
         {
            _loc16_ = new MGrid_background();
            _loc16_.x = 170;
            _loc16_.y = _loc7_.y + (_loc7_.height - _loc16_.height >> 1);
            _loc16_.addChild(_loc8_);
            _loc8_.x = _loc16_.width - _loc8_.height >> 1;
            _loc8_.y = _loc16_.height - _loc8_.height >> 1;
            _loc2_.addChild(_loc16_);
         }
         if(Boolean(param1.desc) && param1.desc != "")
         {
            if(String(param1.desc).substr(0,5) == "<br/>")
            {
               param1.desc = param1.desc.substr(5);
            }
            _loc17_ = new TextField();
            _loc17_.setTextFormat(_loc4_);
            _loc17_.defaultTextFormat = _loc4_;
            _loc17_.textColor = 16777215;
            _loc17_.multiline = true;
            _loc17_.wordWrap = true;
            _loc17_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + param1.desc + "</font>";
            _loc17_.width = MAX_WIDTH;
            _loc17_.x = PADDING;
            _loc17_.y = _loc3_;
            _loc17_.autoSize = TextFieldAutoSize.LEFT;
            _loc3_ += _loc17_.height;
            _loc2_.addChild(_loc17_);
         }
         _loc9_ = new LineHPicF();
         _loc9_.width = MAX_WIDTH;
         _loc9_.x = PADDING;
         _loc9_.y = _loc3_ + 5;
         _loc3_ += 5 + _loc9_.height;
         _loc2_.addChild(_loc9_);
         var _loc10_:String = "";
         var _loc11_:String = (param1.endure && param1.maxEndure) == -1 ? CN.MTOOTIP_MAX_ENDURE : param1.endure + "/" + param1.maxEndure;
         _loc10_ += setTextColor(CN.MTOOTIP_ENDURE + _loc11_ + "<br/>",16777215);
         _loc10_ += setTextColor(CN.MTOOTIP_STRENGH_LEVEL + param1.strengthLevel + "<br/>",16777215);
         _loc10_ += setTextColor(CN.MTOOTIP_BASS_ARRT + "<br/>  ",16751126);
         if(param1.baseAttrList.length > 0)
         {
            _loc18_ = "";
            _loc19_ = 0;
            for each(_loc20_ in param1.baseAttrList)
            {
               if(_loc19_ == param1.baseAttrList.length - 1)
               {
                  _loc18_ += getKeYinNameStr(_loc20_.subAttrType) + "　+" + _loc20_.subArrtValue;
               }
               else
               {
                  _loc18_ += getKeYinNameStr(_loc20_.subAttrType) + "　+" + _loc20_.subArrtValue + "<br/>  ";
               }
               _loc19_++;
            }
            _loc10_ += setTextColor(_loc18_,16733336);
         }
         if(Boolean(param1.exceptionList) && param1.exceptionList.length > 0)
         {
            _loc10_ += setTextColor("<br/>" + LangUtil.get("MTOOTIP_TESHU_NENGLI"),16751126);
            for each(_loc21_ in param1.exceptionList)
            {
               _loc10_ += setTextColor("<br/>  " + API.skillHandler.getRingSkillDesc(_loc21_.skillId,_loc21_.skillLevel),16751126);
            }
         }
         var _loc12_:TextField = new TextField();
         _loc12_.setTextFormat(_loc4_);
         _loc12_.defaultTextFormat = _loc4_;
         _loc12_.multiline = true;
         _loc12_.wordWrap = true;
         _loc12_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + _loc10_ + "</font>";
         _loc12_.width = MAX_WIDTH;
         _loc12_.x = PADDING;
         _loc12_.y = _loc3_ + 5;
         _loc12_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_ += 5 + _loc12_.height;
         _loc2_.addChild(_loc12_);
         var _loc13_:TextFormat = new TextFormat();
         _loc13_.align = TextFormatAlign.CENTER;
         _loc13_.leading = 4;
         var _loc14_:String = "";
         if(param1.createTime > 0)
         {
            _loc14_ += setTextColor(LangUtil.get("JIBAN_ZHENGMING") + "  " + param1.coupleName + "<br/>",9349336);
            _loc14_ += setTextColor(LangUtil.get("MTOOTIP_DINGQING_RIQI") + BaseUtil.getCNDateString(param1.createTime) + "<br/>",9349336);
         }
         _loc14_ += setTextColor(param1.canTrade ? CN.MTOOTIP_NOT_CANTRADE : CN.MTOOTIP_CANTRADE,9349336);
         var _loc15_:TextField = new TextField();
         _loc15_.setTextFormat(_loc13_);
         _loc15_.defaultTextFormat = _loc13_;
         _loc15_.width = MAX_WIDTH;
         _loc15_.multiline = true;
         _loc15_.x = PADDING;
         _loc15_.y = _loc3_ + 5;
         _loc15_.htmlText = _loc14_;
         _loc15_.autoSize = TextFieldAutoSize.CENTER;
         _loc3_ += 5 + _loc15_.height;
         _loc2_.addChild(_loc15_);
         _loc2_.width = MAX_WIDTH + PADDING * 2 - 3;
         _loc2_.height = _loc3_ + PADDING;
         return _loc2_;
      }
   }
}

