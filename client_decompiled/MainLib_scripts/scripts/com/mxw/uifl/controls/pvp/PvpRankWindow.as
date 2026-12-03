package com.mxw.uifl.controls.pvp
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class PvpRankWindow extends UIWindow
   {
      
      private var _closeBtn:MButton3;
      
      private var _list:List;
      
      public function PvpRankWindow()
      {
         super(380,400,false);
      }
      
      public function setData(param1:Array) : void
      {
         if(param1)
         {
            this._list.dataProvider = new DataProvider(param1);
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:Point = null;
         var _loc4_:DisplayObject = null;
         super.createChildren();
         title = LangUtil.get("PVP_YINGXIONGBANG");
         _contentBg = new MYellow_background();
         _contentBg.y = 38;
         _contentBg.x = UIConfig.CONTENT_GAP;
         _contentBg.width = _width - UIConfig.CONTENT_GAP * 2;
         _contentBg.height = _height - 38 - UIConfig.CONTENT_GAP;
         addChild(_contentBg);
         _loc1_ = new MPane_background();
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = _contentBg.y + 15;
         _loc1_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc1_.height = _contentBg.height - 45;
         addChild(_loc1_);
         this._list = new List();
         this._list.x = _loc1_.x + UIConfig.BORDER_GAP;
         this._list.y = _loc1_.y + 27;
         this._list.rowHeight = 23;
         this._list.width = _loc1_.width - UIConfig.BORDER_GAP * 2 - 2;
         this._list.height = _loc1_.height - 32;
         addChild(this._list);
         this._list.setStyle("cellRenderer",PvpRankItemRenderer);
         _loc2_ = new Point();
         _loc2_.x = this._list.x;
         _loc2_.y = _loc1_.y + UIConfig.BORDER_GAP + 2;
         var _loc3_:Number = 40;
         this.createListLable(LangUtil.get("RANK_LIST_RANK_NAME"),_loc2_,_loc3_);
         _loc2_.x += _loc3_;
         _loc3_ = 140;
         this.createListLable(LangUtil.get("GAME_PLAYER_NAME"),_loc2_,_loc3_);
         _loc2_.x += _loc3_;
         _loc3_ = 80;
         this.createListLable(LangUtil.get("FAMILLY_GONGXIAN_WINDOW_LEVEL"),_loc2_,_loc3_);
         _loc2_.x += _loc3_;
         _loc3_ = 60;
         this.createListLable(LangUtil.get("PVP_QUSHI"),_loc2_,_loc3_,false);
         _loc4_ = new LineHPicF();
         _loc4_.width = this._list.width;
         _loc4_.x = this._list.x;
         _loc4_.y = _loc2_.y + 18;
         addChild(_loc4_);
         this._closeBtn = new MButtonF();
         this._closeBtn.text = LangUtil.get("DIALOG_BTN_STOP_DIALOG");
         this._closeBtn.x = (_width - this._closeBtn.width) / 2;
         this._closeBtn.y = _loc1_.y + _loc1_.height + 3;
         addChild(this._closeBtn);
         this._closeBtn.addEventListener(MouseEvent.CLICK,onCloseBtnClick);
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
   }
}

