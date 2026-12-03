package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class SiQingManManPanel extends MUIComponent
   {
      
      private var _huoDouRule:TextArea2;
      
      private var _infoLabel:MGlowLabel;
      
      private var _flowerCnt:int;
      
      private var _btn:MButton3;
      
      public function SiQingManManPanel(param1:int)
      {
         this._flowerCnt = param1;
         super();
      }
      
      public function destroy() : void
      {
         this._btn.removeEventListener(MouseEvent.CLICK,this.lingQuHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         ChunJieHuoDongManager.getInstance().requestSiQingManManPrize();
      }
      
      public function updateInfo(param1:int) : void
      {
         this._infoLabel.htmlText = CN.replaceString(LangUtil.get("SIQINGMANMAN_INFO"),param1);
      }
      
      override protected function createChildren() : void
      {
         var _loc3_:Sprite = null;
         var _loc5_:Sprite = null;
         setSize(481,314);
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_huodongguize") as Class;
         var _loc2_:Sprite = new _loc1_() as Sprite;
         _loc2_.x = UIConfig.CONTENT_GAP;
         _loc2_.y = 20;
         addChild(_loc2_);
         this._huoDouRule = new TextArea2(UIConfig.UI_WHITE);
         this._huoDouRule.adjustContent = false;
         this._huoDouRule.hasGlow = true;
         this._huoDouRule.paddingH = 0;
         this._huoDouRule.leading = 4;
         this._huoDouRule.setSize(_width - UIConfig.CONTENT_GAP,120);
         this._huoDouRule.setPosition(UIConfig.BORDER_GAP,_loc2_.y + _loc2_.height + UIConfig.BORDER_GAP);
         this._huoDouRule.htmlText = LangUtil.get("SIQINGMANMAN_RULE");
         addChild(this._huoDouRule);
         _loc3_ = new MPane_background();
         _loc3_.width = 469;
         _loc3_.height = 133;
         _loc3_.x = UIConfig.CONTENT_GAP;
         _loc3_.y = this._huoDouRule.y + this._huoDouRule.height + 10;
         addChild(_loc3_);
         var _loc4_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_meiguihuacont") as Class;
         _loc5_ = new _loc4_() as Sprite;
         _loc5_.x = UIConfig.CONTENT_GAP;
         _loc5_.y = 20;
         _loc3_.addChild(_loc5_);
         this._infoLabel = new MGlowLabel();
         this._infoLabel.adjustContent = false;
         this._infoLabel.setSize(_loc3_.width - _loc5_.width - 10,20);
         this._infoLabel.setPosition(_loc5_.x + _loc5_.width,_loc5_.y);
         _loc3_.addChild(this._infoLabel);
         this._btn = new MButtonF();
         this._btn.width = UIConfig.btn_width_four;
         this._btn.x = _loc3_.width - this._btn.width - UIConfig.CONTENT_GAP;
         this._btn.y = _loc3_.height - this._btn.height - UIConfig.CONTENT_GAP;
         this._btn.text = LangUtil.get("KILLDASHEWAN_BTN_TXT");
         this._btn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         _loc3_.addChild(this._btn);
         this.updateInfo(this._flowerCnt);
      }
   }
}

