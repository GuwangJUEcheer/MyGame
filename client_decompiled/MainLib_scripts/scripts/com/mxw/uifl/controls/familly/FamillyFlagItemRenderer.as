package com.mxw.uifl.controls.familly
{
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.flag.MapFlagInfo;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.controls.component.CommonItemRenderer;
   import flash.events.Event;
   
   public class FamillyFlagItemRenderer extends CommonItemRenderer
   {
      
      private var _pointLabel:MLabel;
      
      private var _flagLabel:MLabel;
      
      private var _levelLabel:MLabel;
      
      private var _famillyLabel:MLabel;
      
      private var _mapLabel:MLabel;
      
      private var _bloodBar:MBar;
      
      public function FamillyFlagItemRenderer()
      {
         super(416,23);
         EventManager.addEventListener(EventManager.Flag_DATAS_CHANGED,this.updateView);
      }
      
      override public function set data(param1:Object) : void
      {
         super.data = param1;
         var _loc2_:MapFlagInfo = _data as MapFlagInfo;
         this._mapLabel.text = StringTool.getMapString(_loc2_.map_id);
         this._pointLabel.text = int(_loc2_.x / 100) + "," + int(_loc2_.y / 100);
         if(_loc2_.bang_id == 0)
         {
            this._flagLabel.text = " ";
            this._levelLabel.text = " ";
            this._famillyLabel.text = " ";
            this._bloodBar.setData(0,0);
            this._bloodBar.visible = false;
         }
         else
         {
            this._flagLabel.text = _loc2_.flag_name;
            this._levelLabel.text = _loc2_.flag_level + "";
            this._famillyLabel.text = _loc2_.bangName;
            this._bloodBar.setData(_loc2_.flag_hp,_loc2_.flag_maxhp);
            this._bloodBar.visible = true;
         }
      }
      
      private function updateView(param1:Event) : void
      {
         this.data = _data;
      }
      
      override protected function createItem() : void
      {
         super.createItem();
         var _loc1_:Number = 0;
         var _loc2_:Number = 80;
         this._mapLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_GREEN);
         _loc1_ += _loc2_;
         _loc2_ = 50;
         this._pointLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._flagLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 40;
         this._levelLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._famillyLabel = cretateLabel(_loc2_,_loc1_,UIConfig.UI_WHITE);
         _loc1_ += _loc2_;
         _loc2_ = 80;
         this._bloodBar = new MBarExpF();
         this._bloodBar.width = _loc2_;
         this._bloodBar.x = _loc1_ - 42;
         this._bloodBar.y = 2;
         this._bloodBar.showTitle = false;
         addChild(this._bloodBar);
         this._flagLabel.enableScrollText = this._famillyLabel.enableScrollText = this._mapLabel.enableScrollText = false;
         this._flagLabel.showTip = this._pointLabel.showTip = this._famillyLabel.showTip = this._mapLabel.showTip = true;
      }
   }
}

