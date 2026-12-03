package com.mxw.uifl.controls.activity
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.api.IActivityWindow;
   import com.mxw.uifl.base.controls.MTabButton;
   import com.mxw.uifl.base.controls.MWindow;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class ActivityWindow extends MWindow implements IActivityWindow
   {
      
      private var selectedTabBtn:MTabButton;
      
      private var background2:Sprite;
      
      private var tabBtn0:MTabButton;
      
      private var tabBtn1:MTabButton;
      
      private var tabBtn2:MTabButton;
      
      private var tabBtn3:MTabButton;
      
      private var taBNames:Array = [];
      
      private var activityPane:ActivityPane;
      
      private var tabBtns:Array;
      
      private var newsPane:ActivityNewsPane;
      
      private var activityCopy:ActivityCopy;
      
      private var data:*;
      
      private var activityWeekPane:ActivityWeekPane;
      
      public function ActivityWindow()
      {
         super();
         this.createUI();
      }
      
      public function setCopyData(param1:Array) : void
      {
         this.data = param1;
         this.activityPane.setData(param1);
      }
      
      public function setNewsData(param1:String, param2:String, param3:Array) : void
      {
         if(this.newsPane)
         {
            this.newsPane.setNewsData(param1,param2,param3);
         }
      }
      
      override public function get width() : Number
      {
         return background.width;
      }
      
      private function createUI() : void
      {
         var _loc1_:MTabButton = null;
         var _loc3_:int = 0;
         background = new MWindow_background();
         background.width = 610;
         background.height = 440;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.background2 = new MYellow_background();
         this.background2.width = background.width - 12;
         this.background2.height = background.height - 39 - 6;
         this.background2.x = 6;
         this.background2.y = 39;
         addChild(this.background2);
         this.activityPane = new ActivityPane(this.background2.width - 10,this.background2.height - 30);
         this.activityPane.x = this.background2.x + 5;
         this.activityPane.y = 64;
         addChild(this.activityPane);
         this.tabBtn0 = new MTabButtonF();
         this.tabBtn1 = new MTabButtonF();
         this.tabBtn2 = new MTabButtonF();
         this.tabBtn3 = new MTabButtonF();
         this.tabBtns = [this.tabBtn0,this.tabBtn3,this.tabBtn1,this.tabBtn2];
         this.taBNames = CN.ACTIVITY_TAB_BTNS;
         this.filterTabBtn(-1);
         var _loc2_:int = int(this.tabBtns.length);
         _loc3_ = 16;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc1_ = this.tabBtns[_loc4_];
            _loc1_.isScale9Grid = false;
            _loc1_.width = 60;
            _loc1_.text = this.taBNames[_loc4_];
            _loc1_.x = _loc3_;
            _loc1_.y = 44;
            addChild(_loc1_);
            _loc3_ += _loc1_.width + 1;
            _loc1_.addEventListener(MouseEvent.CLICK,this.__onTabClick,false,0,true);
            _loc4_++;
         }
         title = CN.ACTIVITY_TITLE;
         this.setTab(this.tabBtn0);
      }
      
      private function __onTabClick(param1:MouseEvent) : void
      {
         this.setTab(param1.currentTarget as MTabButton);
      }
      
      private function setTab(param1:MTabButton) : void
      {
         if(this.selectedTabBtn)
         {
            this.selectedTabBtn.enabled = true;
         }
         this.selectedTabBtn = param1;
         this.selectedTabBtn.enabled = false;
         this.activityPane.visible = param1.text == this.getTabBtanName(this.tabBtn0);
         if(param1.text == this.getTabBtanName(this.tabBtn2) && !this.newsPane)
         {
            this.newsPane = new ActivityNewsPane(this.background2.width - 10,this.background2.height - 30);
            this.newsPane.x = this.background2.x + 5;
            this.newsPane.y = 64;
            this.newsPane.visible = false;
            addChildAt(this.newsPane,getChildIndex(this.activityPane));
         }
         else if(param1.text == this.getTabBtanName(this.tabBtn1) && !this.activityCopy)
         {
            this.activityCopy = new ActivityCopy(this.background2.width - 10,this.background2.height - 30);
            this.activityCopy.x = this.background2.x + 5;
            this.activityCopy.y = 64;
            this.activityCopy.visible = false;
            addChildAt(this.activityCopy,getChildIndex(this.activityPane));
         }
         else if(param1.text == this.getTabBtanName(this.tabBtn3) && !this.activityWeekPane)
         {
            this.activityWeekPane = new ActivityWeekPane(this.background2.width - 10,this.background2.height - 30);
            this.activityWeekPane.x = this.background2.x + 5;
            this.activityWeekPane.y = 64;
            this.activityWeekPane.visible = false;
            addChildAt(this.activityWeekPane,getChildIndex(this.activityPane));
         }
         if(this.newsPane)
         {
            this.newsPane.visible = param1.text == this.getTabBtanName(this.tabBtn2);
         }
         if(this.activityCopy)
         {
            this.activityCopy.visible = param1.text == this.getTabBtanName(this.tabBtn1);
            this.activityCopy.setData(this.data);
         }
         if(this.activityWeekPane)
         {
            this.activityWeekPane.visible = param1.text == this.getTabBtanName(this.tabBtn3);
            this.activityWeekPane.setData(this.data);
         }
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      private function getTabBtanName(param1:MTabButton) : String
      {
         var _loc2_:int = 0;
         var _loc3_:int = int(this.tabBtns.length);
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            if(this.tabBtns[_loc2_] == param1)
            {
               return this.tabBtns[_loc2_].text;
            }
            _loc2_++;
         }
         return "";
      }
      
      private function filterTabBtn(param1:int = 1) : void
      {
         if(param1 < 0)
         {
            return;
         }
         this.tabBtns.splice(param1,1);
         this.taBNames.splice(param1,1);
      }
   }
}

