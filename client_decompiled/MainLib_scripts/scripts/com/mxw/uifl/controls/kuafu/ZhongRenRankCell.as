package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.war.WarWorldcupResultInfo;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.MenuManager;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class ZhongRenRankCell extends CommonItemRenderer
   {
      
      private var _xiaoZuField:MLabel;
      
      private var _zhuWeiField:MLabel;
      
      private var _zhuWeiBtn:MButton3;
      
      private var _nameField:MLabel;
      
      private var _timeField:MLabel;
      
      private var zhongRenInfo:ZhongRenExamInfo = ZhongRenExamInfo.getInstance();
      
      public function ZhongRenRankCell()
      {
         super(468,23);
      }
      
      public function clickMenuHandler(param1:String) : void
      {
         if(param1 == LangUtil.get("MAIL_EXAMINE"))
         {
            KuaFuManager.getInstance().viewCharInfo(WarWorldcupResultInfo(_data).charId);
         }
      }
      
      private function removeZhuWeiButton() : void
      {
         if(Boolean(this._zhuWeiBtn) && Boolean(this._zhuWeiBtn.parent))
         {
            removeChild(this._zhuWeiBtn);
         }
         this._zhuWeiBtn = null;
         this._zhuWeiField.align = "center";
         this._zhuWeiField.x = this._timeField.x + this._timeField.width;
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 60;
         this._xiaoZuField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 180;
         this._nameField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 140;
         this._timeField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._zhuWeiField = cretateLabel(_loc2_,_loc1_);
         this._zhuWeiBtn = new MButtonF();
         this._zhuWeiBtn.width = UIConfig.btn_width_two;
         this._zhuWeiBtn.visible = false;
         addChild(this._zhuWeiBtn);
      }
      
      private function createZhuWeiButton(param1:String) : void
      {
         if(this._zhuWeiBtn)
         {
            this._zhuWeiBtn.text = param1;
            this._zhuWeiBtn.x = this._timeField.x + this._timeField.width + 2;
            this._zhuWeiBtn.visible = true;
            this._zhuWeiBtn.addEventListener(MouseEvent.CLICK,this.zhuWeiHandler);
            this._zhuWeiField.align = "left";
            this._zhuWeiField.x = this._zhuWeiBtn.x + this._zhuWeiBtn.width + 2;
         }
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         var _loc2_:WarWorldcupResultInfo = _data as WarWorldcupResultInfo;
         this._xiaoZuField.text = CN.replaceString(LangUtil.get("ZHONGREN_ZHUWEI_ZU_NAME"),_loc2_.xiaoZu);
         this._nameField.text = _loc2_.name;
         this._timeField.text = this.zhongRenInfo.getStringTime2(_loc2_.nextWarTime * 1000);
         this._zhuWeiField.text = _loc2_.zhuWeiCnt + "";
         if(KuaFuManager.getInstance().zhuWeiRound == 1)
         {
            this.createZhuWeiButton(LangUtil.get("ZHONGREN_ZHUWEI_BUTTON_NAME"));
         }
         else if(KuaFuManager.getInstance().zhuWeiRound == 2 && KuaFuManager.getInstance().zhuWeiId == _loc2_.charId)
         {
            this.createZhuWeiButton(LangUtil.get("ZHONGREN_GUANKAN_BUTTON_NAME"));
         }
         else
         {
            this.removeZhuWeiButton();
         }
      }
      
      override protected function clickHandler(param1:MouseEvent) : void
      {
         super.clickHandler(param1);
         var _loc2_:Point = new Point(param1.stageX,param1.stageY);
         MenuManager.getInstance().showMenu([LangUtil.get("MAIL_EXAMINE")],_loc2_,null,this.clickMenuHandler);
      }
      
      private function zhuWeiHandler(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         var _loc2_:Point = new Point(this._zhuWeiBtn.x + this._zhuWeiBtn.width,this._zhuWeiBtn.y + this._zhuWeiBtn.height);
         _loc2_ = this.localToGlobal(_loc2_);
         KuaFuManager.getInstance().showZhuWeiSureWindow(_loc2_,_data as WarWorldcupResultInfo);
      }
   }
}

