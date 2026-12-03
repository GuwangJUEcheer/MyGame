package com.mxw.uifl.controls.activityTask
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.containers.ScrollPane;
   import fl.controls.ScrollPolicy;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.GlowFilter;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.setTimeout;
   import gs.TweenLite;
   
   public class ActivityTaskWindow extends MWindow
   {
      
      private static var rewardArr:Array = new Array(8);
      
      private static var listArr:Array = new Array(15);
      
      private var listContainer:Sprite;
      
      private var background2:Sprite;
      
      private var rewardX:int;
      
      private var background1:Sprite;
      
      private var maskMcWidth:Number;
      
      private var rewardY:int;
      
      private const TOTAL_HUOYUEDU:int = 150;
      
      private var mBarExpF:MBarExpF;
      
      private var listScrollPane:ScrollPane;
      
      private const REWARD_WIDTH:int = 150;
      
      private var introTxt:MLabel;
      
      private var _curSpeed:int = 1;
      
      private const REWARD_HEIGHT:int = 98;
      
      private var receiveBtn:MButtonF;
      
      private var _curBlue:int = 4;
      
      public function ActivityTaskWindow()
      {
         super();
         this.init();
      }
      
      public function updateGotLevel(param1:int) : void
      {
         var _loc2_:int = 0;
         if(param1 > -1)
         {
            _loc2_ = -1;
            while(_loc2_ < param1)
            {
               rewardArr[_loc2_ + 1].setEnabled(false);
               _loc2_++;
            }
            if(ActivityTaskManager.getInstance().hasNew)
            {
               this.onShandong(false);
               ActivityTaskManager.getInstance().updateHuoyueduBtnMode(false);
            }
         }
      }
      
      private function onClickReceiveBtn(param1:MouseEvent) : void
      {
         ActivityTaskManager.getInstance().requestGetGain();
      }
      
      public function updateShowPanel(param1:Array, param2:int, param3:int) : void
      {
         this.setLeftCount(param1);
         this.updateGotLevel(param2);
         this.setDataBottom(param2,param3);
      }
      
      private function onShandong(param1:Boolean = true) : void
      {
         if(param1)
         {
            this.receiveBtn.enabled = true;
            addEventListener(Event.ENTER_FRAME,this.__onEnterFrame,false,0,true);
         }
         else
         {
            removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
            this.receiveBtn.filters = null;
            this.receiveBtn.enabled = false;
         }
      }
      
      public function init() : void
      {
         background = new MWindow_background();
         background.width = 715;
         background.height = 500;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         title = CN.HUO_YUE_DU;
         this.background1 = new MYellow_background();
         this.background1.width = background.width - 12;
         this.background1.height = background.height - 39 - 6;
         this.background1.x = 6;
         this.background1.y = 39;
         addChild(this.background1);
         this.background2 = new MPane_background();
         this.background2.width = 385;
         this.background2.height = 400;
         this.background2.x = 6;
         this.background2.y = 6;
         this.background1.addChild(this.background2);
         this.rewardX = this.background2.x + this.background2.width + 2;
         this.rewardY = this.background2.y;
         this.listContainer = new Sprite();
         this.listScrollPane = new ScrollPane();
         this.listScrollPane.width = this.background2.width - 10;
         this.listScrollPane.height = this.background2.height - 15;
         this.listScrollPane.x = 3;
         this.listScrollPane.y = 5;
         this.listScrollPane.source = this.listContainer;
         this.listScrollPane.verticalScrollPolicy = ScrollPolicy.ON;
         this.listScrollPane.horizontalScrollPolicy = ScrollPolicy.OFF;
         this.background2.addChild(this.listScrollPane);
         this.listScrollPane.update();
         this.bottomUI();
         this.setDataLeft();
         this.setDataRight();
         ActivityTaskManager.getInstance().showPanel();
      }
      
      private function setLeftCount(param1:Array) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < 15)
         {
            listArr[_loc2_].setCount(param1[_loc2_]);
            _loc2_++;
         }
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         this.destroy();
         super.onCloseBtnClick(param1);
      }
      
      private function setDataRight() : void
      {
         var _loc3_:Object = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Huoyuedu,"info");
         var _loc2_:int = 0;
         while(_loc2_ < 8)
         {
            this.addRewardPane(_loc2_);
            if(_loc2_ & 1)
            {
               this.rewardX -= this.REWARD_WIDTH + 3;
               this.rewardY += this.REWARD_HEIGHT + 3;
            }
            else
            {
               this.rewardX += this.REWARD_WIDTH + 3;
            }
            _loc3_ = ObjectAccessor.getFromObject(_loc1_,[_loc2_.toString()]);
            rewardArr[_loc2_].setData(_loc3_);
            _loc2_++;
         }
      }
      
      private function setDataLeft() : void
      {
         var _loc3_:Object = null;
         var _loc1_:Object = ImgUtil.getImg(ImgType.Huoyuedu,"taskInfo");
         var _loc2_:int = 0;
         while(_loc2_ < 15)
         {
            this.addListPane(_loc2_);
            _loc3_ = ObjectAccessor.getFromObject(_loc1_,[_loc2_.toString()]);
            listArr[_loc2_].setData(_loc3_);
            _loc2_++;
         }
         this.listContainer.graphics.beginFill(0,0);
         this.listContainer.graphics.drawRect(0,0,this.listScrollPane.width - 25,listArr[14].y + listArr[14].height);
         this.listContainer.graphics.endFill();
         this.listScrollPane.update();
      }
      
      private function __onEnterFrame(param1:Event) : void
      {
         this.receiveBtn.filters = [new GlowFilter(16773120,1,this._curBlue,this._curBlue,4,1,false,false)];
         this._curBlue += this._curSpeed * 1;
         if(this._curBlue >= 20)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 4)
         {
            this._curSpeed *= -1;
         }
      }
      
      override public function get height() : Number
      {
         return background.height;
      }
      
      private function addListPane(param1:int) : void
      {
         listArr[param1] = new ActivityTaskPaneCell();
         listArr[param1].x = 3;
         listArr[param1].y = param1 > 0 ? listArr[param1 - 1].y + listArr[param1 - 1].height + 1 : 0;
         this.listContainer.addChild(listArr[param1]);
      }
      
      private function addRewardPane(param1:int) : void
      {
         rewardArr[param1] = new RewardPane();
         rewardArr[param1].x = this.rewardX;
         rewardArr[param1].y = this.rewardY;
         this.background1.addChild(rewardArr[param1]);
      }
      
      public function destroy() : void
      {
         rewardArr = [];
         var _loc1_:int = 0;
         while(_loc1_ < listArr.length)
         {
            listArr[_loc1_].destroy();
            listArr[_loc1_] = null;
            _loc1_++;
         }
         listArr = [];
         this.receiveBtn.removeEventListener(MouseEvent.CLICK,this.onClickReceiveBtn);
         if(this.hasEventListener(Event.ENTER_FRAME))
         {
            removeEventListener(Event.ENTER_FRAME,this.__onEnterFrame);
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function setDataBottom(param1:int, param2:int) : void
      {
         this.mBarExpF.tf.text = param2.toString() + "/" + this.TOTAL_HUOYUEDU.toString();
         TweenLite.to(this.mBarExpF.maskMc,0.5,{"width":this.maskMcWidth * param2 / this.TOTAL_HUOYUEDU});
         var _loc3_:int = int(ActivityTaskManager.getInstance().levelArr[param1 + 1]);
         if(param1 < 7 && _loc3_ <= param2)
         {
            this.onShandong(true);
            ActivityTaskManager.getInstance().updateHuoyueduBtnMode(true);
         }
         else
         {
            this.onShandong(false);
            ActivityTaskManager.getInstance().updateHuoyueduBtnMode(false);
         }
      }
      
      private function bottomUI() : void
      {
         var format:TextFormat = null;
         format = new TextFormat();
         format.align = TextFormatAlign.LEFT;
         format.size = 12;
         format.bold = true;
         this.introTxt = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
         setTimeout(function():void
         {
            introTxt.textField.defaultTextFormat = format;
            introTxt.textField.setTextFormat(format);
         },100);
         this.introTxt.adjustContent = false;
         this.introTxt.width = 60;
         this.introTxt.height = 20;
         this.introTxt.text = CN.HUO_YUE_INTRO;
         this.introTxt.x = 50;
         this.introTxt.y = 422;
         this.mBarExpF = new MBarExpF();
         this.mBarExpF.width = 450;
         this.mBarExpF.height = 26;
         this.mBarExpF.x = this.introTxt.x + 30;
         this.mBarExpF.y = this.introTxt.y;
         this.mBarExpF.label.text = "";
         this.maskMcWidth = this.mBarExpF.maskMc.width;
         this.mBarExpF.maskMc.width = 0;
         this.background1.addChild(this.mBarExpF);
         this.background1.addChild(this.introTxt);
         this.receiveBtn = new MButtonF();
         this.receiveBtn.x = this.mBarExpF.x + this.mBarExpF.width + 30;
         this.receiveBtn.y = this.mBarExpF.y;
         this.receiveBtn.tf.text = CN.LINGQU_JIANGLI;
         this.background1.addChild(this.receiveBtn);
         this.receiveBtn.addEventListener(MouseEvent.CLICK,this.onClickReceiveBtn);
      }
   }
}

