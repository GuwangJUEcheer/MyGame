package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.war.WarChampionInfo;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.MenuManager;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class KuaFuActivityCell extends CommonItemRenderer
   {
      
      private var _jiFenLabel:MLabel;
      
      private var _battleField:MLabel;
      
      private var _shengliLabel:MLabel;
      
      private var _nameField:MLabel;
      
      private var _levelField:MLabel;
      
      private var _serverField:MLabel;
      
      public function KuaFuActivityCell()
      {
         super(468,23);
      }
      
      override protected function clickHandler(param1:MouseEvent) : void
      {
         super.clickHandler(param1);
         var _loc2_:Point = new Point(param1.stageX,param1.stageY);
         MenuManager.getInstance().showMenu([LangUtil.get("MAIL_EXAMINE")],_loc2_,null,this.clickMenuHandler);
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 60;
         this._battleField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 120;
         this._nameField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 100;
         this._serverField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 60;
         this._levelField = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 60;
         this._shengliLabel = cretateLabel(_loc2_,_loc1_);
         _loc1_ += _loc2_;
         _loc2_ = 60;
         this._jiFenLabel = cretateLabel(_loc2_,_loc1_);
      }
      
      public function clickMenuHandler(param1:String) : void
      {
         if(param1 == LangUtil.get("MAIL_EXAMINE"))
         {
            KuaFuManager.getInstance().viewCharInfo(WarChampionInfo(_data).character_id);
         }
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         var _loc2_:WarChampionInfo = _data as WarChampionInfo;
         this._battleField.text = _loc2_.war_channel_id + "";
         this._nameField.text = _loc2_.name;
         this._serverField.text = "[" + _loc2_.lianyun_name + "]" + _loc2_.world_id + LangUtil.get("COMMON_QU");
         this._levelField.text = _loc2_.level + "";
         this._shengliLabel.text = _loc2_.win_prob + "";
         this._jiFenLabel.text = _loc2_.fame + "";
      }
   }
}

