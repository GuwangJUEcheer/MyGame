package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class ZhanDouInfoWindow extends MWindow
   {
      
      private var _zhenYingBtn:MGlowBtn;
      
      private var _quitBtn:MButton3;
      
      private var _geRenTxtArr:Array;
      
      private var _rightArrowBtn:Sprite;
      
      private var _zhenYingTxtArr:Array;
      
      private var _leftArrowBtn:Sprite;
      
      private var _muyeManager:MuYeDaZhanManager = MuYeDaZhanManager.getInstance();
      
      private var _geRenBtn:MGlowBtn;
      
      private var _geGenInfo:MGlowLabel;
      
      private var _titlebg:Sprite;
      
      private var _isGeRenRank:Boolean = true;
      
      private var _titleTfArr:Array;
      
      private var _infoBg:Sprite;
      
      private var _list:List;
      
      public function ZhanDouInfoWindow()
      {
         super();
         isRespondESCKey = false;
         this.createUI();
      }
      
      private function onArrowHandler(param1:MouseEvent) : void
      {
         switch(param1.currentTarget.name)
         {
            case "rightarrow":
               this.showView(false);
               break;
            case "leftarrow":
               this.showView(true);
         }
      }
      
      private function showView(param1:Boolean) : void
      {
         var _loc3_:DisplayObject = null;
         var _loc2_:int = 0;
         while(_loc2_ < numChildren)
         {
            _loc3_ = getChildAt(_loc2_);
            _loc3_.visible = param1;
            _loc2_++;
         }
         this._leftArrowBtn.visible = !param1;
      }
      
      private function quitHandler(param1:MouseEvent) : void
      {
         this._muyeManager.requestQuitZhanChang();
      }
      
      override public function resize() : void
      {
         this.x = Config.STAGE_WIDTH - this.width;
         this.y = API.ui.content.questTrackerWindow.y;
         this._muyeManager.resize();
      }
      
      public function updateTitle() : void
      {
         var _loc1_:Array = null;
         if(this._isGeRenRank)
         {
            _loc1_ = this._geRenTxtArr;
         }
         else
         {
            _loc1_ = this._zhenYingTxtArr;
         }
         var _loc2_:uint = 0;
         while(_loc2_ < this._titleTfArr.length)
         {
            MGlowLabel(this._titleTfArr[_loc2_]).text = _loc1_[_loc2_];
            _loc2_++;
         }
      }
      
      private function createUI() : void
      {
         var _loc2_:Point = null;
         this._titlebg = new TrackerTitleSKin();
         addChild(this._titlebg);
         this._leftArrowBtn = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdLeftArrow",true).mcIgnoreLoading;
         addChild(this._leftArrowBtn);
         this._rightArrowBtn = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdRightArrow",true).mcIgnoreLoading;
         addChild(this._rightArrowBtn);
         this._leftArrowBtn.x = this._rightArrowBtn.x = this._titlebg.width - 20;
         this._leftArrowBtn.y = this._rightArrowBtn.y = 2;
         this._leftArrowBtn.name = "leftarrow";
         this._rightArrowBtn.name = "rightarrow";
         this._leftArrowBtn.useHandCursor = this._leftArrowBtn.buttonMode = this._rightArrowBtn.useHandCursor = this._rightArrowBtn.buttonMode = this._leftArrowBtn.mouseEnabled = this._rightArrowBtn.mouseEnabled = true;
         this._leftArrowBtn.visible = false;
         this._rightArrowBtn.addEventListener(MouseEvent.CLICK,this.onArrowHandler,false,0,true);
         this._leftArrowBtn.addEventListener(MouseEvent.CLICK,this.onArrowHandler,false,0,true);
         this._infoBg = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdBg",true).mcIgnoreLoading;
         this._infoBg.mouseEnabled = false;
         this._infoBg.y = this._titlebg.y + this._titlebg.height - 6;
         addChild(this._infoBg);
         this._geRenTxtArr = LangUtil.get("MUYEBATTLE_GEREN_LABEL").split("#");
         this._zhenYingTxtArr = LangUtil.get("MUYEBATTLE_ZHENYING_LABEL").split("#");
         this._titleTfArr = [];
         var _loc1_:int = 35;
         _loc2_ = new Point();
         _loc2_.x = 5;
         _loc2_.y = this._titlebg.y + this._titlebg.height;
         this.createListLable(this._geRenTxtArr[0],_loc2_,_loc1_);
         _loc2_.x += _loc1_;
         _loc1_ = 90;
         this.createListLable(this._geRenTxtArr[1],_loc2_,_loc1_);
         _loc2_.x += _loc1_;
         _loc1_ = 35;
         this.createListLable(this._geRenTxtArr[2],_loc2_,_loc1_,false);
         var _loc3_:Sprite = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdhLine",true).mcIgnoreLoading;
         _loc3_.width = this._titlebg.width;
         _loc3_.y = _loc2_.y + 18;
         addChild(_loc3_);
         this._geRenBtn = new MGlowBtn();
         this._geRenBtn.setLabel = LangUtil.get("MUYEBATTLE_GEREN_RANK");
         this._geRenBtn.x = 5;
         this._geRenBtn.y = 2;
         this._geRenBtn.name = "geren";
         addChild(this._geRenBtn);
         this._geRenBtn.addEventListener(MGlowBtn.SELECTED_BUTTON,this.onTabClickHandler,false,0,true);
         this._zhenYingBtn = new MGlowBtn();
         this._zhenYingBtn.setLabel = LangUtil.get("MUYEBATTLE_ZHENYING_RANK");
         this._zhenYingBtn.x = this._geRenBtn.x + this._geRenBtn.width + 10;
         this._zhenYingBtn.y = 2;
         this._zhenYingBtn.name = "zhenying";
         addChild(this._zhenYingBtn);
         this._zhenYingBtn.addEventListener(MGlowBtn.SELECTED_BUTTON,this.onTabClickHandler,false,0,true);
         this._geRenBtn.useHandCursor = this._geRenBtn.buttonMode = this._zhenYingBtn.useHandCursor = this._zhenYingBtn.buttonMode = this._geRenBtn.mouseEnabled = this._zhenYingBtn.mouseEnabled = true;
         this._list = new List();
         this._list.width = this._titlebg.width - 5;
         this._list.height = 200;
         this._list.rowHeight = 20;
         this._list.setStyle("cellRenderer",ZhanDouInfoCell);
         this._list.move(0,_loc2_.y + 18);
         addChild(this._list);
         this._geGenInfo = new MGlowLabel();
         this._geGenInfo.width = this._titlebg.width - 50;
         this._geGenInfo.height = 25;
         this._geGenInfo.setPosition(UIConfig.BORDER_GAP,this._list.y + this._list.height);
         this._geGenInfo.htmlText = "";
         addChild(this._geGenInfo);
         this._quitBtn = new MButtonF();
         this._quitBtn.width = UIConfig.btn_width_four;
         this._quitBtn.text = LangUtil.get("MUYEBATTLE_QUIT_BTN");
         this._quitBtn.y = this._geGenInfo.y + 20;
         this._quitBtn.x = this._titlebg.width - this._quitBtn.width - UIConfig.BORDER_GAP;
         addChild(this._quitBtn);
         this._quitBtn.addEventListener(MouseEvent.CLICK,this.quitHandler,false,0,true);
         this._geRenBtn.defaultSelect = true;
      }
      
      public function updateview() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:DataProvider = null;
         var _loc4_:Array = null;
         if(this._geGenInfo)
         {
            _loc1_ = SelfZhanDouInfo.getInstance().jifen;
            _loc2_ = SelfZhanDouInfo.getInstance().killCnt;
            this._geGenInfo.htmlText = CN.replaceString(LangUtil.get("MUYEBATTLE_GEREN_INFO"),_loc1_,_loc2_);
            _loc4_ = [];
            if(this._isGeRenRank)
            {
               _loc4_ = this._muyeManager.totalPlayerArr.slice(0,10);
               _loc3_ = new DataProvider(_loc4_);
            }
            else
            {
               _loc3_ = new DataProvider(this._muyeManager.totalZhenYingArr);
            }
            this.updateTitle();
            this._list.dataProvider = _loc3_;
         }
      }
      
      public function quitZhanDou() : void
      {
         super.onCloseBtnClick(null);
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new UISwfMovieClipAgent("UISwf_MuYeBattle_zdvLine",true).mcIgnoreLoading;
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y + 2;
            addChild(_loc6_);
         }
         this._titleTfArr.push(_loc5_);
      }
      
      private function onTabClickHandler(param1:Event) : void
      {
         switch(param1.target.name)
         {
            case "geren":
               this._zhenYingBtn.resetStat();
               this._isGeRenRank = true;
               this.updateview();
               break;
            case "zhenying":
               this._geRenBtn.resetStat();
               this._isGeRenRank = false;
               this.updateview();
         }
      }
   }
}

