package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.events.PageEvent;
   import com.mxw.uifl.base.utils.PageComponent;
   import com.mxw.uifl.controls.component.LeafBorder;
   import fl.controls.List;
   import fl.controls.ScrollPolicy;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class MarryHongBaoWindow extends UIWindow
   {
      
      private var shouYiLb:MLableInput;
      
      private var bg:LeafBorder;
      
      private var lingQuBtn:MButton3;
      
      private var _pageComponent:PageComponent;
      
      private var _data:Array = [];
      
      private var hongBaoList:List;
      
      private var renCiLb:MLableInput;
      
      private var shengYuLb:MLableInput;
      
      public function MarryHongBaoWindow()
      {
         super(300,445,true);
         title = LangUtil.get("MARRY_HONGBAOLIST_TITLE");
      }
      
      private function setValue() : void
      {
         var _loc1_:String = String(MarryTableManager.getInstance().renci);
         var _loc2_:String = String(MarryTableManager.getInstance().shouyi);
         var _loc3_:String = String(MarryTableManager.getInstance().shengyu);
         this.renCiLb.value = _loc1_;
         this.shouYiLb.value = _loc2_;
         this.shengYuLb.value = _loc3_;
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_WHITE;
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
      
      override protected function drawWindowLayout() : void
      {
         super.drawWindowLayout();
         _contentBg.height = _height - 60;
      }
      
      private function __setPage(param1:PageEvent) : void
      {
         this.requestData(this._pageComponent.indexBegin,this._pageComponent.indexEnd);
      }
      
      private function requestData(param1:int = 0, param2:int = 12) : void
      {
         var _loc3_:Array = this._data;
         param2 = param2 >= _loc3_.length ? int(_loc3_.length) : param2;
         var _loc4_:Array = _loc3_.slice(param1,param2);
         this.hongBaoList.dataProvider = new DataProvider(_loc4_);
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:Point = null;
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObject = null;
         this._data = MarryTableManager.getInstance().hbArrList;
         setContentBgPos(UIConfig.CONTENT_GAP,30);
         _loc1_ = new Point(10,37);
         var _loc2_:Number = 110;
         this.createListLable(LangUtil.get("MARRY_HONGBAO_BINGKEMING"),_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 60;
         this.createListLable(LangUtil.get("MARRY_HONGBAO_LEVEL"),_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 90;
         this.createListLable(LangUtil.get("MARRY_HAOBAO_NUM"),_loc1_,_loc2_,false);
         _loc3_ = new LineHPicF();
         _loc3_.x = 10;
         _loc3_.y = _loc1_.y + 20;
         _loc3_.width = _contentBg.width - UIConfig.CONTENT_GAP;
         addChild(_loc3_);
         this.hongBaoList = new List();
         this.hongBaoList.x = _loc3_.x + 2;
         this.hongBaoList.y = _loc3_.y + 2;
         this.hongBaoList.width = _loc3_.width - 4;
         this.hongBaoList.height = 230;
         this.hongBaoList.rowHeight = 22;
         this.hongBaoList.rowCount = 10;
         this.hongBaoList.horizontalScrollPolicy = this.hongBaoList.verticalScrollPolicy = ScrollPolicy.OFF;
         this.hongBaoList.setStyle("cellRenderer",MarryHongBaoCell);
         this.hongBaoList.dataProvider = new DataProvider(this._data);
         addChild(this.hongBaoList);
         _loc4_ = new LineHPicF();
         _loc4_.x = 10;
         _loc4_.y = this.hongBaoList.y + this.hongBaoList.height + 3;
         _loc4_.width = _contentBg.width - UIConfig.CONTENT_GAP;
         addChild(_loc4_);
         this._pageComponent = new PageComponent(this._data.length,10,5);
         this._pageComponent.addEventListener(PageEvent.SET_PAGE,this.__setPage,false,0,true);
         this._pageComponent.x = this.hongBaoList.x + (this.hongBaoList.width - this._pageComponent.width) >> 1;
         this._pageComponent.y = this.hongBaoList.y + this.hongBaoList.height + UIConfig.BORDER_GAP;
         addChild(this._pageComponent);
         this.bg = new LeafBorder(0);
         this.bg.x = this.hongBaoList.x;
         this.bg.y = this.hongBaoList.y + this.hongBaoList.height + 30;
         this.bg.width = this.hongBaoList.width;
         this.bg.height = 100;
         addChild(this.bg);
         this.renCiLb = new MLableInput();
         this.renCiLb.title = LangUtil.get("MARRY_HONGBAO_RENCI");
         this.renCiLb.x = this.bg.x + UIConfig.CONTENT_GAP;
         this.renCiLb.y = this.bg.y + UIConfig.CONTENT_GAP;
         addChild(this.renCiLb);
         this.shouYiLb = new MLableInput();
         this.shouYiLb.title = LangUtil.get("MARRY_HONGBAO_SHOUYI");
         this.shouYiLb.x = this.renCiLb.x;
         this.shouYiLb.y = this.renCiLb.y + this.renCiLb.height + UIConfig.TEXT_GAP;
         addChild(this.shouYiLb);
         this.shengYuLb = new MLableInput();
         this.shengYuLb.title = LangUtil.get("MARRY_HONGBAO_SHENGYU");
         this.shengYuLb.x = this.renCiLb.x;
         this.shengYuLb.y = this.shouYiLb.y + this.shouYiLb.height + UIConfig.TEXT_GAP;
         addChild(this.shengYuLb);
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.showTip = false;
         _loc5_.setSize(this.bg.width,20);
         _loc5_.setPosition(this.shengYuLb.x,this.shengYuLb.y + this.shengYuLb.height + UIConfig.TEXT_GAP);
         _loc5_.text = LangUtil.get("MARRY_HONGBAO_ZHUYI");
         _loc5_.color = UIConfig.UI_RED;
         addChild(_loc5_);
         this.lingQuBtn = new MButtonF();
         this.lingQuBtn = new MButtonF();
         this.lingQuBtn.width = UIConfig.btn_width_four;
         this.lingQuBtn.x = 300 - this.lingQuBtn.width >> 1;
         this.lingQuBtn.y = 445 - this.lingQuBtn.height - UIConfig.BORDER_GAP;
         this.lingQuBtn.text = LangUtil.get("MARRY_LINGHONGBAO_BTN");
         this.lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler,false,0,true);
         addChild(this.lingQuBtn);
         this.setValue();
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         MarryTableManager.getInstance().requestLingQuHongBao(API.dataCenter.stats.id);
         API.ui.content.setDOShow(UIConfig.MARRY_HONGBAO_WINDOW,false);
      }
   }
}

