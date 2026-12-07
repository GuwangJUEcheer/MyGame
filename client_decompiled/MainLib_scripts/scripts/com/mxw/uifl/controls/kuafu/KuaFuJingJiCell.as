package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.paihang.PaiHangInfo;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.MenuManager;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import fl.controls.listClasses.ListData;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class KuaFuJingJiCell extends CommonItemRenderer
   {
      
      private var _jiFenLabel:MLabel;
      
      private var _nameField:MLabel;
      
      private var _rankField:MLabel;
      
      public function KuaFuJingJiCell()
      {
         super(360,21);
      }
      
      override protected function clickHandler(param1:MouseEvent) : void
      {
         super.clickHandler(param1);
         var _loc2_:Point = new Point(param1.stageX,param1.stageY);
         MenuManager.getInstance().showMenu([LangUtil.get("MAIL_EXAMINE")],_loc2_,null,this.clickMenuHandler);
      }
      
      public function clickMenuHandler(param1:String) : void
      {
         if(param1 == LangUtil.get("MAIL_EXAMINE"))
         {
            API.ui.clickCharacter(PaiHangInfo(_data).charId);
         }
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 60;
         this._rankField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 166;
         this._nameField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 138;
         this._jiFenLabel = cretateLabel(_loc2_,_loc1_);
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         var _loc2_:PaiHangInfo = _data as PaiHangInfo;
         this._nameField.text = _loc2_.name;
         this._jiFenLabel.text = _loc2_.value + "";
         this._rankField.text = _loc2_.index + "";
      }
      
      override public function set listData(param1:ListData) : void
      {
         super.listData = param1;
         if(_listData.index == 0)
         {
            this._jiFenLabel.color = this._nameField.color = this._rankField.color = UIConfig.UI_GREEN;
         }
         else if(_listData.index == 1 || _listData.index == 2)
         {
            this._jiFenLabel.color = this._nameField.color = this._rankField.color = UIConfig.UI_BLUE;
         }
         else
         {
            this._jiFenLabel.color = this._nameField.color = this._rankField.color = UIConfig.UI_WHITE;
         }
      }
   }
}

