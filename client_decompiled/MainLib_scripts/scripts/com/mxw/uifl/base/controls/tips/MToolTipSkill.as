package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.events.UIMainEvent;
   import com.mxw.uifl.utils.SkillUtil;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class MToolTipSkill extends MToolTip
   {
      
      private static const MAX_WIDTH:int = 236;
      
      public static const SKILL_TYPE_PLAYER:int = 0;
      
      public static const SKILL_TYPE_PET:int = 1;
      
      private var _skillType:int;
      
      public function MToolTipSkill()
      {
         super();
      }
      
      public static function createToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null, param4:int = 0) : MToolTipSkill
      {
         var _loc5_:MToolTipSkill = new MToolTipSkill();
         _loc5_._skillType = param4;
         _loc5_.showToolTip(param1,param2,param3);
         return _loc5_;
      }
      
      private function createDefaultTipSprite() : Sprite
      {
         var _loc2_:int = 0;
         var _loc4_:TextFormat = null;
         var _loc5_:TextField = null;
         var _loc6_:MovieClip = null;
         var _loc7_:TextField = null;
         var _loc8_:Sprite = null;
         var _loc1_:Sprite = new ToolTip_background();
         _loc2_ = PADDING;
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.font = CN.COMMON_FONT;
         _loc3_.leading = 4;
         _loc4_ = new TextFormat();
         _loc4_.align = TextFormatAlign.CENTER;
         _loc4_.color = 16776960;
         _loc4_.font = CN.COMMON_FONT;
         _loc4_.size = 14;
         _loc4_.bold = true;
         _loc5_ = new TextField();
         _loc5_.width = MAX_WIDTH;
         _loc5_.height = 20;
         _loc5_.x = PADDING;
         _loc5_.y = _loc2_;
         _loc5_.setTextFormat(_loc4_);
         _loc5_.defaultTextFormat = _loc4_;
         _loc5_.htmlText = _value.name ? _value.name : "";
         _loc2_ += _loc5_.height;
         _loc1_.addChild(_loc5_);
         _loc6_ = PicTool.getSkillPic(_value.id);
         if(this._skillType == SKILL_TYPE_PLAYER)
         {
            _loc6_ = PicTool.getSkillPic(_value.id);
         }
         else
         {
            _loc6_ = PicTool.getPetSkillPic(_value.id);
         }
         if(_loc6_)
         {
            _loc8_ = new MGrid_background();
            _loc8_.x = 170;
            _loc8_.y = _loc2_ + 10;
            _loc8_.addChild(_loc6_);
            _loc6_.x = _loc6_.y = 3;
            _loc1_.addChild(_loc8_);
         }
         _loc7_ = new TextField();
         _loc7_.setTextFormat(_loc3_);
         _loc7_.defaultTextFormat = _loc3_;
         _loc7_.textColor = 16777215;
         _loc7_.multiline = true;
         _loc7_.wordWrap = true;
         _loc7_.htmlText = _value.desc;
         _loc7_.width = MAX_WIDTH;
         _loc7_.x = PADDING;
         _loc7_.y = _loc2_ + 5;
         _loc7_.autoSize = TextFieldAutoSize.LEFT;
         _loc2_ += 5 + _loc7_.height;
         _loc1_.addChild(_loc7_);
         _loc1_.width = MAX_WIDTH + PADDING * 2 - 3;
         _loc1_.height = _loc2_ + PADDING;
         return _loc1_;
      }
      
      override protected function setValue() : void
      {
         var _loc1_:Sprite = null;
         if(_value)
         {
            if(_value.hasOwnProperty("isLunHuiYanSkill"))
            {
               if(_value.isLunHuiYanSkill)
               {
                  _value = this._skillType == SKILL_TYPE_PLAYER ? MToolTipLunHuiYanSkill.formatLunHuiSkillInfo(_value) : SkillUtil.formatPetSkillInfo(_value);
               }
            }
            else
            {
               _value = this._skillType == SKILL_TYPE_PLAYER ? SkillUtil.formatSkillInfo(_value) : SkillUtil.formatPetSkillInfo(_value);
            }
            _loc1_ = this.createDefaultTipSprite();
            addChild(_loc1_);
         }
      }
      
      override protected function __onMouseRollOver(param1:MouseEvent) : void
      {
         var _loc2_:UIMainEvent = new UIMainEvent(UIMainEvent.UI_REMOVE_ITEM_INFO_WINDOW);
         UIMainEvent.dispatcher.dispatchEvent(_loc2_);
         super.__onMouseRollOver(param1);
      }
   }
}

