package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   
   public class BandMoneyPane extends Sprite
   {
      
      public var bandMoneyText:MLabel;
      
      public var bandMoneyLabel:MLabel;
      
      public var bandMoneyTipText:MLabel;
      
      public function BandMoneyPane()
      {
         super();
         this.init();
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function init() : void
      {
         var _loc1_:Sprite = new MTextInput_background();
         _loc1_.width = 168;
         _loc1_.height = 20;
         addChild(_loc1_);
         var _loc2_:Sprite = new MIconGoldYuanBaoBindF();
         _loc2_.x = 4;
         _loc2_.y = 4;
         addChild(_loc2_);
         this.bandMoneyLabel = BaseUtil.getLabel(CN.CASH_SHOP_BAND_MONEY,UIConfig.UI_ORANGE,true);
         this.setLabel(this.bandMoneyLabel,27,0,60,18);
         this.bandMoneyText = BaseUtil.getLabel("0",UIConfig.UI_WHITE,true);
         this.setLabel(this.bandMoneyText,87,0,75,18);
         this.bandMoneyTipText = BaseUtil.getLabel(CN.CASH_SHOP_BAND_MONEY_TIP,UIConfig.UI_GREEN,true);
         this.setLabel(this.bandMoneyTipText,171,0,284,18);
      }
   }
}

