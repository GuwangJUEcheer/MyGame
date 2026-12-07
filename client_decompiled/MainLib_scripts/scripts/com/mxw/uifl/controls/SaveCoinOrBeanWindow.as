package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.TradeWindowEvent;
   import flash.events.MouseEvent;
   
   public class SaveCoinOrBeanWindow extends SaveAndTakeMoneyWindow
   {
      
      public function SaveCoinOrBeanWindow()
      {
         super();
      }
      
      override public function setData(param1:Number, param2:Boolean) : void
      {
         saveOrTakeTf.text = "";
         _isSave = param2;
         tmpCoin = param1;
         if(param2)
         {
            title = CN.TRADK_MONEY_TITLE;
            tf1.htmlText = "<font color=\"#ff9100\">" + CN.PACK_MONEY + "</font>";
            tf2.htmlText = CN.TRADK_MONEY;
         }
         else
         {
            title = CN.TRADK_YUANBAO_TITLE;
            tf1.htmlText = CN.PACK_YUANBAO;
            tf2.htmlText = CN.TRADK_YUANBAO;
         }
         holdMoneyTf.text = "" + BaseUtil.formatNumber(param1);
         this.setPng();
      }
      
      override protected function setPng() : void
      {
         if(coinPng)
         {
            this.removeChild(coinPng);
            coinPng = null;
         }
         if(_isSave)
         {
            coinPng = new MIconGoldCoinF();
            coinPng.x = 28;
            coinPng.y = 59;
            addChild(coinPng);
         }
         else
         {
            coinPng = new MIconGoldYuanBaoF();
            coinPng.x = 28;
            coinPng.y = 61;
            addChild(coinPng);
         }
      }
      
      override protected function onClickOkBtn(param1:MouseEvent) : void
      {
         var _loc3_:TradeWindowEvent = null;
         var _loc2_:Number = Number(saveOrTakeTf.text);
         if(_isSave)
         {
            _loc3_ = new TradeWindowEvent(TradeWindowEvent.COIN_NUMBER);
         }
         else
         {
            _loc3_ = new TradeWindowEvent(TradeWindowEvent.YUANBAO_NUMBER);
         }
         if(_loc2_ >= 0)
         {
            _loc3_.coinTrade = _loc2_;
            EventManager.dispatchEvent(_loc3_);
         }
         onCloseBtnClick(null);
      }
   }
}

