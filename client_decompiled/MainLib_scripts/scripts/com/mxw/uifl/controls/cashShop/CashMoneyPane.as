package com.mxw.uifl.controls.cashShop
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   
   public class CashMoneyPane extends Sprite
   {
      
      public var bandMoneyIcon:Sprite;
      
      public var cashMoneyIcon:Sprite;
      
      public var payBtn:ProgramButton;
      
      public var bandMoneyText:MLabel;
      
      public var cashMoneyText:MLabel;
      
      public var cashMoneyTipText:MLabel;
      
      public function CashMoneyPane()
      {
         super();
         this.init();
      }
      
      private function onClickCZ(param1:MouseEvent) : void
      {
         Config.WentToParamUrl(Config.ChargeUrl,"_blank");
      }
      
      private function newBackground() : void
      {
         var _loc2_:Sprite = null;
         var _loc1_:Sprite = new MTextInput_background();
         _loc1_.y = 1;
         _loc1_.width = 120;
         _loc1_.height = 20;
         addChild(_loc1_);
         _loc2_ = new MTextInput_background();
         _loc2_.x = 122;
         _loc2_.y = 1;
         _loc2_.width = 120;
         _loc2_.height = 20;
         addChild(_loc2_);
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
         this.newBackground();
         this.payBtn = new ProgramButton();
         this.payBtn.style = {"upSkin":BaseUtil.getLocalPath() + CN.CHONG_ZHI_BUTTON_UPSKIN};
         this.payBtn.x = 530;
         this.payBtn.y = -4;
         addChild(this.payBtn);
         this.payBtn.addEventListener(MouseEvent.CLICK,this.onClickCZ,false,0,true);
         this.bandMoneyIcon = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         this.bandMoneyIcon.x = 126;
         this.bandMoneyIcon.y = 5;
         addChild(this.bandMoneyIcon);
         this.cashMoneyIcon = new MIconGoldYuanBaoF();
         this.cashMoneyIcon.x = 4;
         this.cashMoneyIcon.y = 5;
         addChild(this.cashMoneyIcon);
         this.cashMoneyText = BaseUtil.getLabel("0",UIConfig.UI_WHITE,true);
         this.cashMoneyText.align = TextFieldAutoSize.RIGHT;
         this.setLabel(this.cashMoneyText,24,1,94,18);
         this.bandMoneyText = BaseUtil.getLabel("0",UIConfig.UI_WHITE,true);
         this.bandMoneyText.align = TextFieldAutoSize.RIGHT;
         this.setLabel(this.bandMoneyText,146,1,94,18);
         if(Config.ybRatioStr)
         {
            this.cashMoneyTipText = BaseUtil.getLabel(Config.ybRatioStr,UIConfig.UI_WHITE,true);
         }
         else
         {
            this.cashMoneyTipText = BaseUtil.getLabel(LangUtil.get("CASH_SHOP_CASH_MONEY_TIP"),UIConfig.UI_WHITE,true);
         }
         this.cashMoneyTipText.align = TextFieldAutoSize.CENTER;
         this.setLabel(this.cashMoneyTipText,437,1,90,18);
         MToolTipText.createToolTip(stage,this.cashMoneyIcon,CN.COIN_BALANCE);
         MToolTipText.createToolTip(stage,this.bandMoneyIcon,CN.DIANJUAN_BALANCE);
         this.payBtn.enabled = Config.getCZEnabled();
         this.payBtn.visible = Config.ENABLE_CZ == "1" ? true : false;
      }
   }
}

