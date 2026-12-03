package com.mxw.uifl.controls.familly
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.FormItem2;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.CommonListSkin;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class SearchPlayerWindow extends UIWindow
   {
      
      private static const LABEL_STRINGS:Array = [CN.GAME_PLAYER_NAME,CN.CHARACTOR_LEVEL,CN.SEARCHPLAYER_WINDOW_MENPAI];
      
      private var _cancelBtn:MButton3;
      
      private var _nameForm:FormItem2;
      
      private var _inviteBtn:MButton3;
      
      private var _searchBtn:MButton3;
      
      private var _pageComponent:PageComponent;
      
      private var _viewBtn:MButton3;
      
      private var _list:List;
      
      private var _viewSource:Array;
      
      public function SearchPlayerWindow()
      {
         super(290,300,true);
      }
      
      private function createBtn(param1:String, param2:Number, param3:Function) : MButton3
      {
         var _loc4_:MButton3 = new MButtonF();
         _loc4_.width = param2;
         _loc4_.text = param1;
         _loc4_.addEventListener(MouseEvent.CLICK,param3,false,0,true);
         addChild(_loc4_);
         return _loc4_;
      }
      
      private function inviteHandler(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            FamillyManager.getInstance().invateToJoinFamilly(this._list.selectedItem.charId);
         }
      }
      
      private function searchHandler(param1:MouseEvent) : void
      {
         if(this._nameForm.contentField.text)
         {
            FamillyManager.getInstance().searchPlayer(this._nameForm.contentField.text);
            this._searchBtn.enabled = false;
         }
      }
      
      private function getPage(param1:int) : Array
      {
         var _loc2_:int = (param1 - 1) * this._pageComponent.pageItems;
         var _loc3_:int = _loc2_ + this._pageComponent.pageItems;
         if(_loc3_ > this._viewSource.length)
         {
            _loc3_ = int(this._viewSource.length);
         }
         return this._viewSource.slice(_loc2_,_loc3_);
      }
      
      override protected function createChildren() : void
      {
         var _loc4_:Point = null;
         var _loc6_:DisplayObject = null;
         super.createChildren();
         title = CN.SELCET_PLAYER_WINDOW_TITLE;
         this._nameForm = new FormItem2();
         this._nameForm.gap = 0;
         this._nameForm.setTitleAndContentSize(54,114);
         this._nameForm.contentField.enableInput = true;
         this._nameForm.contentField.align = "left";
         this._nameForm.title = CN.PLAYER_NAME + "：";
         addChild(this._nameForm);
         this._nameForm.x = _contentBg.x + 40;
         this._nameForm.y = _contentBg.y + UIConfig.BORDER_GAP;
         this._searchBtn = this.createBtn(CN.TROOP_SEARCH_BTN,UIConfig.btn_width_two,this.searchHandler);
         this._searchBtn.x = this._nameForm.x + this._nameForm.width + 2;
         this._searchBtn.y = this._nameForm.y;
         var _loc1_:DisplayObject = new LineHPicF();
         _loc1_.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         _loc1_.x = _contentBg.x + UIConfig.BORDER_GAP;
         _loc1_.y = this._nameForm.y + this._nameForm.height + 5;
         addChild(_loc1_);
         var _loc2_:MGlowLabel = new MGlowLabel();
         _loc2_.color = UIConfig.UI_WHITE;
         _loc2_.setPosition(_loc1_.x,_loc1_.y);
         _loc2_.text = CN.SEARCH_RESULTS;
         addChild(_loc2_);
         var _loc3_:CommonListSkin = new CommonListSkin(23,true);
         _loc3_.width = _loc1_.width;
         _loc3_.rowNum = 5;
         _loc3_.y = _loc2_.y + _loc2_.height + 2;
         _loc3_.x = _loc1_.x;
         addChild(_loc3_);
         _loc4_ = new Point();
         _loc4_.x = _loc3_.x + 3;
         _loc4_.y = _loc3_.y + 3;
         var _loc5_:Number = 135;
         this.createListLable(LABEL_STRINGS[0],_loc4_,_loc5_);
         _loc4_.x += _loc5_;
         _loc5_ = 53;
         this.createListLable(LABEL_STRINGS[1],_loc4_,_loc5_);
         _loc4_.x += _loc5_;
         _loc5_ = 70;
         this.createListLable(LABEL_STRINGS[2],_loc4_,_loc5_,false);
         _loc6_ = new LineHPicF();
         _loc6_.width = _loc3_.width - 6;
         _loc6_.x = _loc3_.x + 3;
         _loc6_.y = _loc4_.y + 20;
         addChild(_loc6_);
         this._list = new List();
         this._list.rowHeight = 23;
         this._list.x = _loc6_.x;
         this._list.y = _loc6_.y + _loc6_.height;
         this._list.width = _loc6_.width;
         this._list.height = 115;
         this._list.setStyle("cellRenderer",SearchPlayerItemRenderer);
         addChild(this._list);
         var _loc7_:MGlowLabel = new MGlowLabel();
         _loc7_.color = UIConfig.UI_ORANGE;
         _loc7_.setPosition(_loc1_.x,this._list.y + this._list.height + 6);
         _loc7_.text = CN.SEARCH_MOHU;
         addChild(_loc7_);
         this._pageComponent = new PageComponent(0);
         this._pageComponent.y = _loc7_.y + 3;
         this._pageComponent.x = _width - this._pageComponent.width - 10;
         this._pageComponent.firstAndLastBtnVisible = false;
         addChild(this._pageComponent);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.updatePageHandler,false,0,true);
         this._viewBtn = this.createBtn(CN.TROOP_SHOW_CHAR_INFO_BTN,UIConfig.btn_width_four,this.viewHandler);
         this._viewBtn.isDelay = true;
         this._viewBtn.x = 40;
         this._viewBtn.y = _height - this._viewBtn.height - UIConfig.BORDER_GAP;
         this._inviteBtn = this.createBtn(CN.SEARCHPLAYER_WINDOW_YAOQING_JIARU,UIConfig.btn_width_four,this.inviteHandler);
         this._inviteBtn.isDelay = true;
         this._inviteBtn.x = (_width - this._inviteBtn.width) / 2;
         this._inviteBtn.y = this._viewBtn.y;
         this._cancelBtn = this.createBtn(CN.COMMON_CANCEL,UIConfig.btn_width_two,this.cancelHandler);
         this._cancelBtn.x = _width - this._cancelBtn.width - 40;
         this._cancelBtn.y = this._viewBtn.y;
      }
      
      private function updateCurrentPage() : void
      {
         this._list.dataProvider = new DataProvider(this.getPage(this._pageComponent.currentPage));
      }
      
      private function viewHandler(param1:MouseEvent) : void
      {
         if(this._list.selectedItem)
         {
            API.ui.clickCharacter(this._list.selectedItem.charId);
         }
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
      
      private function updatePageHandler(param1:PageEvent) : void
      {
      }
      
      private function cancelHandler(param1:MouseEvent) : void
      {
         onCloseBtnClick(null);
      }
      
      public function setData(param1:Array) : void
      {
         this._searchBtn.enabled = true;
         if(!param1)
         {
            param1 = [];
         }
         this._viewSource = param1;
         this._pageComponent.reset(this._viewSource.length,5);
         this.updateCurrentPage();
      }
   }
}

