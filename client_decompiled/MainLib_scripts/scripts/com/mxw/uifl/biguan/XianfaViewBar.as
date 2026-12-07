package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.events.TextEvent;
   import flash.text.TextField;
   
   public class XianfaViewBar extends MWindow
   {
      
      public static var LIMIT_LEVEL:int = 23;
      
      private var tf:TextField;
      
      private var data:Object;
      
      public function XianfaViewBar()
      {
         super();
         this.init();
         isDrag = false;
         isRespondESCKey = false;
      }
      
      private function init() : void
      {
         this.tf = new TextField();
         this.tf.height = 20;
         this.tf.x = 0;
         this.tf.y = 0;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.selectable = false;
         addChild(this.tf);
      }
      
      public function updateXianfaClewWindow() : void
      {
         if(API.ui.content.xianfaClewWindow)
         {
            API.ui.content.xianfaClewWindow.setData({
               "cash":this.data.cash,
               "zq":this.data.zq
            });
         }
      }
      
      public function distory() : void
      {
         if(API.ui.content.xianfaClewWindow)
         {
            API.ui.content.xianfaClewWindow.onCloseBtnClick(null);
         }
      }
      
      public function setData(param1:Object) : void
      {
         this.data = param1;
         if(param1.index >= param1.count)
         {
            this.tf.htmlText = CN.replaceString(LangUtil.get("XIANFA_BAR_WINDOW_COUNT_1"),param1.index,param1.count);
            this.tf.removeEventListener(TextEvent.LINK,this.onClickTf);
            this.distory();
            return;
         }
         this.tf.htmlText = CN.replaceString(LangUtil.get("XIANFA_BAR_WINDOW_COUNT_2"),param1.index,param1.count);
         this.tf.addEventListener(TextEvent.LINK,this.onClickTf,false,0,true);
         this.updateXianfaClewWindow();
      }
      
      private function onClickTf(param1:TextEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(!API.ui.content.xianfaClewWindow)
         {
            API.ui.content.showXianfaClewWindow({
               "cash":this.data.cash,
               "zq":this.data.zq
            });
         }
      }
   }
}

