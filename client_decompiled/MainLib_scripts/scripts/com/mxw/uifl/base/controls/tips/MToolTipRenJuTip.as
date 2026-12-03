package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MToolTipRenJuTip extends MToolTipItem
   {
      
      public function MToolTipRenJuTip()
      {
         super();
      }
      
      public static function createRenJuTip(param1:Object, param2:Object = null) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         if(param1)
         {
            _loc4_ = createRenJuTipSprite(param1);
            _loc3_.addChild(_loc4_);
         }
         if(!_loc4_)
         {
            return _loc3_;
         }
         var _loc5_:int = _loc4_.width;
         var _loc6_:int = _loc4_.height;
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,_loc5_,_loc6_);
         _loc3_.graphics.endFill();
         return _loc3_;
      }
      
      public static function createRenJuTipSprite(param1:Object) : Sprite
      {
         var _loc2_:Sprite = null;
         var _loc3_:int = 0;
         var _loc5_:TextFormat = null;
         var _loc7_:TextField = null;
         var _loc8_:MovieClip = null;
         var _loc9_:MovieClip = null;
         var _loc14_:Sprite = null;
         var _loc18_:Sprite = null;
         var _loc19_:String = null;
         var _loc20_:TextField = null;
         var _loc21_:String = null;
         var _loc22_:Object = null;
         var _loc23_:String = null;
         var _loc24_:int = 0;
         var _loc25_:Object = null;
         var _loc26_:String = null;
         var _loc27_:int = 0;
         var _loc28_:Object = null;
         _loc2_ = new ToolTip_background();
         _loc3_ = PADDING;
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.leading = 4;
         _loc5_ = new TextFormat();
         _loc5_.align = TextFormatAlign.CENTER;
         _loc5_.color = UIConfig.UI_PINK;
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
         _loc9_ = PicTool.getItemPic(param1.id,PicTool.ICON);
         if(_loc9_)
         {
            _loc18_ = new EquipAptitudePinkF();
            _loc18_.x = 170;
            _loc18_.y = _loc7_.y + (_loc7_.height - _loc18_.height >> 1);
            _loc2_.addChild(_loc18_);
            _loc9_.x = _loc18_.x + (_loc18_.width - _loc9_.width >> 1);
            _loc9_.y = _loc18_.y + (_loc18_.height - _loc9_.height >> 1);
            _loc2_.addChild(_loc9_);
            _loc8_ = new EquipAnimationF();
            _loc8_.x = _loc8_.y = 1;
            _loc8_.mouseChildren = _loc8_.mouseEnabled = false;
            _loc9_.addChild(_loc8_);
         }
         if(Boolean(param1.desc) && param1.desc != "")
         {
            if(param1.desc.substr(0,5) == "<br/>")
            {
               param1.desc = param1.desc.substr(5);
            }
            _loc19_ = "";
            _loc19_ += param1.desc + "";
            if(Boolean(param1.specialAttrList) && param1.specialAttrList.length > 0)
            {
               _loc19_ += setTextColor("<br/>" + CN.MTOOTIP_SPECIAL_ARRT + "<br/>",UIConfig.UI_GREEN);
               _loc21_ = "";
               for each(_loc22_ in param1.specialAttrList)
               {
                  switch(_loc22_.type)
                  {
                     case "JOB_SKILL_LEVEL":
                        _loc21_ += CN.replaceString(LangUtil.get("ZHIYE_SKILL_LEVEL"),_loc22_.value) + "\r";
                        break;
                     case "WORLD_SKILL_LEVEL":
                        _loc21_ += CN.replaceString(LangUtil.get("SHIJIE_SKILL_LEVEL"),_loc22_.value) + "\r";
                        break;
                     case "ANTI_SEAL_PET":
                        _loc21_ += CN.replaceString(LangUtil.get("ITEMFACTORY_ANQI_SEAL_PET"),_loc22_.value) + "\r";
                  }
               }
               _loc19_ += setTextColor(_loc21_,UIConfig.UI_GREEN);
            }
            _loc20_ = new TextField();
            _loc20_.setTextFormat(_loc4_);
            _loc20_.defaultTextFormat = _loc4_;
            _loc20_.textColor = 16777215;
            _loc20_.multiline = true;
            _loc20_.wordWrap = true;
            _loc20_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + _loc19_ + "</font>";
            _loc20_.width = MAX_WIDTH;
            _loc20_.x = PADDING;
            _loc20_.y = _loc3_;
            _loc20_.autoSize = TextFieldAutoSize.LEFT;
            _loc3_ += _loc20_.height;
            _loc2_.addChild(_loc20_);
         }
         var _loc10_:Sprite = new LineHPicF();
         _loc10_.width = MAX_WIDTH;
         _loc10_.x = PADDING;
         _loc10_.y = _loc3_ + 5;
         _loc3_ += 5 + _loc10_.height;
         _loc2_.addChild(_loc10_);
         var _loc11_:String = "";
         var _loc12_:String = CN.MTOOTIP_MAX_ENDURE;
         _loc11_ += setTextColor(CN.MTOOTIP_ENDURE + _loc12_ + "<br/>",UIConfig.UI_GREEN);
         _loc11_ += setTextColor(CN.MTOOTIP_BASS_ARRT + "<br/> ",16751126);
         if(Boolean(param1.baseAttrList) && param1.baseAttrList.length > 0)
         {
            _loc23_ = "";
            _loc24_ = 0;
            for each(_loc25_ in param1.baseAttrList)
            {
               if(_loc24_ == param1.baseAttrList.length - 1)
               {
                  _loc23_ += getBaseAttrName(_loc25_.subAttrType) + "　+" + _loc25_.subArrtValue;
               }
               else
               {
                  _loc23_ += getBaseAttrName(_loc25_.subAttrType) + "　+" + _loc25_.subArrtValue + "<br/> ";
               }
               _loc24_++;
            }
            _loc11_ += setTextColor(_loc23_,UIConfig.UI_WHITE);
         }
         if(Boolean(param1.plusAttrList) && param1.plusAttrList.length > 0)
         {
            if(param1.maxPlusAttr == param1.plusAttrList[0].subArrtValue)
            {
               _loc11_ += setTextColor("<br/>" + LangUtil.get("MTOOTIP_PLUS_ARRT_1") + "<br/>",16751126);
            }
            else
            {
               _loc11_ += setTextColor("<br/>" + CN.MTOOTIP_PLUS_ARRT + "<br/>",16751126);
            }
            _loc26_ = " ";
            _loc27_ = 0;
            for each(_loc28_ in param1.plusAttrList)
            {
               if(_loc27_ == param1.plusAttrList.length - 1)
               {
                  if(_loc28_.subArrtValue == param1.maxPlusAttr)
                  {
                     _loc26_ += getBaseAttrName(_loc28_.subAttrType) + "　+" + _loc28_.subArrtValue + LangUtil.get("MTOOTIP_MANMENGHUAN_ZHI");
                  }
                  else
                  {
                     _loc26_ += getBaseAttrName(_loc28_.subAttrType) + "　+" + _loc28_.subArrtValue + CN.replaceString(LangUtil.get("MTOOTIP_ZUIDA_KETISHENG_DEMENGHUANZHI"),param1.maxPlusAttr);
                  }
               }
               else if(_loc28_.subArrtValue == param1.maxPlusAttr)
               {
                  _loc26_ += getBaseAttrName(_loc28_.subAttrType) + "　+" + _loc28_.subArrtValue + LangUtil.get("MTOOTIP_MANMENGHUAN_ZHI") + "<br/> ";
               }
               else
               {
                  _loc26_ += getBaseAttrName(_loc28_.subAttrType) + "　+" + _loc28_.subArrtValue + CN.replaceString(LangUtil.get("MTOOTIP_ZUIDA_KETISHENG_DEMENGHUANZHI"),param1.maxPlusAttr) + "<br/> ";
               }
               _loc27_++;
            }
            _loc11_ += setTextColor(_loc26_,UIConfig.UI_ZHI_SE);
         }
         var _loc13_:TextField = new TextField();
         _loc13_.setTextFormat(_loc4_);
         _loc13_.defaultTextFormat = _loc4_;
         _loc13_.multiline = true;
         _loc13_.wordWrap = true;
         _loc13_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + _loc11_ + "</font>";
         _loc13_.width = MAX_WIDTH;
         _loc13_.x = PADDING;
         _loc13_.y = _loc3_ + 5;
         _loc13_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_ += 5 + _loc13_.height;
         _loc2_.addChild(_loc13_);
         _loc14_ = new LineHPicF();
         _loc14_.width = MAX_WIDTH;
         _loc14_.x = PADDING;
         _loc14_.y = _loc3_ + 5;
         _loc3_ += 5 + _loc14_.height;
         _loc2_.addChild(_loc14_);
         var _loc15_:TextFormat = new TextFormat();
         _loc15_.align = TextFormatAlign.CENTER;
         _loc15_.leading = 4;
         var _loc16_:String = "";
         _loc16_ += setTextColor(param1.canTrade ? CN.MTOOTIP_NOT_CANTRADE : CN.MTOOTIP_CANTRADE,9349336);
         var _loc17_:TextField = new TextField();
         _loc17_.setTextFormat(_loc15_);
         _loc17_.defaultTextFormat = _loc15_;
         _loc17_.width = MAX_WIDTH;
         _loc17_.multiline = true;
         _loc17_.x = PADDING;
         _loc17_.y = _loc3_ + 5;
         _loc17_.htmlText = _loc16_;
         _loc17_.autoSize = TextFieldAutoSize.CENTER;
         _loc3_ += 5 + _loc17_.height;
         _loc2_.addChild(_loc17_);
         _loc2_.width = MAX_WIDTH + PADDING * 2 - 3;
         _loc2_.height = _loc3_ + PADDING;
         return _loc2_;
      }
   }
}

