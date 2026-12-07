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
   import flash.utils.setTimeout;
   
   public class DoubleCardPanel extends MUIComponent
   {
      
      private var _huoDouRule:TextArea2;
      
      private var _useDoubleTime:MGlowLabel;
      
      private var _todayCnt:int;
      
      private var _zuoRiCardNum:MGlowLabel;
      
      private var _tiJiaoCardBtn:MButton3;
      
      private var _yesterdayCnt:int;
      
      private var _JinRiCardNum:MGlowLabel;
      
      public function DoubleCardPanel(param1:int, param2:int)
      {
         this._yesterdayCnt = param1;
         this._todayCnt = param2;
         super();
      }
      
      private function refInfo() : void
      {
         ChunJieHuoDongManager.getInstance().requestGetMultigainCardInfo();
      }
      
      public function destroy() : void
      {
         this._tiJiaoCardBtn.removeEventListener(MouseEvent.CLICK,this.tiJiaoCardHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function updateInfo(param1:int, param2:int, param3:int) : void
      {
         this._zuoRiCardNum.htmlText = CN.replaceString(LangUtil.get("DOUBLECARD_ZUORI"),param1);
         this._useDoubleTime.htmlText = CN.replaceString(LangUtil.get("DOUBLECARD_TIME"),param2);
         this._JinRiCardNum.htmlText = CN.replaceString(LangUtil.get("DOUBLECARD_JINRI"),param3);
      }
      
      private function tiJiaoCardHandler(param1:MouseEvent) : void
      {
         ChunJieHuoDongManager.getInstance().requestChunjieHuodong_requestSubmitMultigainCard();
         setTimeout(this.refInfo,500);
      }
      
      override protected function createChildren() : void
      {
         var _loc3_:Sprite = null;
         setSize(481,314);
         this._zuoRiCardNum = new MGlowLabel();
         this._zuoRiCardNum.adjustContent = false;
         this._zuoRiCardNum.setSize(_width - 2 * UIConfig.CONTENT_GAP,20);
         this._zuoRiCardNum.setPosition(UIConfig.CONTENT_GAP,UIConfig.CONTENT_GAP);
         addChild(this._zuoRiCardNum);
         this._useDoubleTime = new MGlowLabel();
         this._useDoubleTime.adjustContent = false;
         this._useDoubleTime.setSize(_width - 2 * UIConfig.CONTENT_GAP,20);
         this._useDoubleTime.setPosition(UIConfig.CONTENT_GAP,this._zuoRiCardNum.y + this._zuoRiCardNum.height);
         addChild(this._useDoubleTime);
         this._JinRiCardNum = new MGlowLabel();
         this._JinRiCardNum.adjustContent = false;
         this._JinRiCardNum.setSize(_width - 2 * UIConfig.CONTENT_GAP,20);
         this._JinRiCardNum.setPosition(UIConfig.CONTENT_GAP,this._useDoubleTime.y + this._useDoubleTime.height);
         addChild(this._JinRiCardNum);
         this._tiJiaoCardBtn = new MButtonF();
         this._tiJiaoCardBtn.width = UIConfig.btn_width_four;
         this._tiJiaoCardBtn.x = 481 - UIConfig.btn_width_four;
         this._tiJiaoCardBtn.y = this._JinRiCardNum.y;
         this._tiJiaoCardBtn.text = LangUtil.get("DOUBLECARD_TIJIAO_BTN_TXT");
         this._tiJiaoCardBtn.addEventListener(MouseEvent.CLICK,this.tiJiaoCardHandler);
         addChild(this._tiJiaoCardBtn);
         var _loc1_:Sprite = new MPane_background();
         _loc1_.width = 471;
         _loc1_.height = 230;
         _loc1_.x = UIConfig.CONTENT_GAP;
         _loc1_.y = this._JinRiCardNum.y + this._JinRiCardNum.height + 10;
         addChild(_loc1_);
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_huodongguize") as Class;
         _loc3_ = new _loc2_() as Sprite;
         _loc3_.x = UIConfig.CONTENT_GAP;
         _loc3_.y = 20;
         _loc1_.addChild(_loc3_);
         this._huoDouRule = new TextArea2(UIConfig.UI_WHITE);
         this._huoDouRule.adjustContent = false;
         this._huoDouRule.hasGlow = true;
         this._huoDouRule.paddingH = 0;
         this._huoDouRule.leading = 4;
         this._huoDouRule.setSize(_loc1_.width - 2 * UIConfig.CONTENT_GAP,_loc1_.height);
         this._huoDouRule.setPosition(UIConfig.CONTENT_GAP,_loc3_.y + _loc3_.height + UIConfig.CONTENT_GAP);
         this._huoDouRule.htmlText = LangUtil.get("DOUBLECARD_RULE");
         _loc1_.addChild(this._huoDouRule);
         this.updateInfo(this._yesterdayCnt,this._yesterdayCnt,this._todayCnt);
      }
   }
}

