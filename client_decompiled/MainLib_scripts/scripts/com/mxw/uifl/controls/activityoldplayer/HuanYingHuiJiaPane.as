package com.mxw.uifl.controls.activityoldplayer
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   
   public class HuanYingHuiJiaPane extends MUIComponent
   {
      
      private var _activityQuestIDs:Array = [6001,6003];
      
      private var _descField:TextArea2;
      
      private var _questManager:QuestDataManager;
      
      private var _questCells:Array;
      
      private const QUEST_OVER:int = 0;
      
      private const QUEST_NO_OVER:int = 1;
      
      public function HuanYingHuiJiaPane()
      {
         super();
      }
      
      private function initUIPanel() : void
      {
         var _loc1_:Sprite = null;
         var _loc2_:Point = null;
         var _loc5_:DisplayObject = null;
         var _loc6_:int = 0;
         var _loc7_:QuestionListCell = null;
         this._descField = new TextArea2(UIConfig.UI_BLUE);
         this._descField.adjustContent = true;
         this._descField.width = 415 - UIConfig.BORDER_GAP;
         this._descField.height = 20;
         this._descField.htmlText = LangUtil.get("OLDPLAYER_RENWU_DESC");
         this._descField.setPosition(UIConfig.BORDER_GAP,UIConfig.BORDER_GAP);
         addChild(this._descField);
         _loc1_ = new MPane_background();
         _loc1_.x = 2;
         _loc1_.y = this._descField.y + this._descField.height + UIConfig.BORDER_GAP;
         _loc1_.width = 412;
         _loc1_.height = 242;
         addChild(_loc1_);
         _loc2_ = new Point();
         _loc2_.x = this._descField.x;
         _loc2_.y = this._descField.y + this._descField.height + UIConfig.BORDER_GAP + 5;
         var _loc3_:Number = 103;
         var _loc4_:Array = LangUtil.get("OLDPLAYER_RENWU_TITLE").split("#");
         this.createListLable(_loc4_[0],_loc2_,_loc3_);
         _loc2_.x += _loc3_;
         _loc3_ = 103;
         this.createListLable(_loc4_[1],_loc2_,_loc3_);
         _loc2_.x += _loc3_;
         _loc3_ = 103;
         this.createListLable(_loc4_[2],_loc2_,_loc3_);
         _loc2_.x += _loc3_;
         _loc3_ = 103;
         this.createListLable(_loc4_[3],_loc2_,_loc3_,false);
         _loc5_ = new LineHPicF();
         _loc5_.width = this._descField.width;
         _loc5_.x = this._descField.x;
         _loc5_.y = _loc2_.y + 20;
         addChild(_loc5_);
         this._questCells = [];
         _loc6_ = 0;
         while(_loc6_ < 9)
         {
            _loc7_ = new QuestionListCell();
            addChild(_loc7_);
            _loc7_.y = _loc6_ * _loc7_.height + 110;
            if(_loc6_ % 2 == 0)
            {
               _loc7_.bg = false;
            }
            this._questCells.push(_loc7_);
            _loc6_++;
         }
         this.updateContent();
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true, param5:uint = 16565145) : void
      {
         var _loc7_:DisplayObject = null;
         var _loc6_:MGlowLabel = new MGlowLabel();
         _loc6_.adjustContent = false;
         _loc6_.color = param5;
         _loc6_.align = "center";
         _loc6_.setPosition(param2.x,param2.y);
         _loc6_.setSize(param3,20);
         _loc6_.text = param1;
         addChild(_loc6_);
         if(param4)
         {
            _loc7_ = new TableSeparatorLineF();
            _loc7_.x = param2.x + param3;
            _loc7_.y = param2.y;
            addChild(_loc7_);
         }
      }
      
      private function setCell(param1:int, param2:int) : void
      {
         var _loc4_:int = 0;
         var _loc3_:uint = 0;
         while(_loc3_ < this._questCells.length)
         {
            if(this._questCells[_loc3_].id == param2)
            {
               if(param1 == this.QUEST_OVER)
               {
                  _loc4_ = _loc3_ - 1;
                  if(_loc4_ >= 0)
                  {
                     if(this._questCells[_loc4_].totaltf == "1/1")
                     {
                        this._questCells[_loc3_].totaltf = "1/1";
                     }
                  }
                  else
                  {
                     _loc4_ = 0;
                     this._questCells[_loc4_].totaltf = "1/1";
                  }
               }
               else
               {
                  this._questCells[_loc3_].totaltf = "0/1";
               }
            }
            _loc3_++;
         }
      }
      
      private function fromWaitQuestions(param1:int) : QuestInfoData
      {
         var _loc2_:QuestInfoData = null;
         for each(_loc2_ in this._questManager.waitQuestions)
         {
            if(_loc2_.questId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function updateCell() : void
      {
         var _loc1_:int = 0;
         var _loc2_:QuestInfoData = null;
         for each(_loc1_ in this._activityQuestIDs)
         {
            _loc2_ = this.fromStartQuestions(_loc1_);
            if(!_loc2_)
            {
               _loc2_ = this.fromWaitQuestions(_loc1_);
            }
            if(!_loc2_)
            {
               this.setCell(this.QUEST_OVER,_loc1_);
            }
            else
            {
               this.setCell(this.QUEST_NO_OVER,_loc1_);
            }
         }
      }
      
      private function fromStartQuestions(param1:int) : QuestInfoData
      {
         var _loc2_:QuestInfoData = null;
         for each(_loc2_ in this._questManager.startQuestions)
         {
            if(_loc2_.questId == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      private function updateContent() : void
      {
         var _loc1_:Array = [];
         var _loc2_:String = LangUtil.get("OLDPLAYER_RENWU_CONTENT_1");
         var _loc3_:Array = _loc2_.split("#");
         _loc1_.push(_loc3_);
         _loc2_ = LangUtil.get("OLDPLAYER_RENWU_CONTENT_2");
         _loc3_ = _loc2_.split("#");
         _loc1_.push(_loc3_);
         var _loc4_:int = 0;
         while(_loc4_ < this._activityQuestIDs.length)
         {
            this._questCells[_loc4_].id = this._activityQuestIDs[_loc4_];
            this._questCells[_loc4_].nameft = _loc1_[_loc4_][0];
            this._questCells[_loc4_].startNpcNametf = _loc1_[_loc4_][1];
            this._questCells[_loc4_].totaltf = _loc1_[_loc4_][2];
            this._questCells[_loc4_].prizetf = _loc1_[_loc4_][3];
            QuestionListCell(this._questCells[_loc4_]).mouseChildren = true;
            _loc4_++;
         }
         this.updateCell();
      }
      
      private function onComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onComplete);
         }
         this.initUIPanel();
      }
      
      override protected function createChildren() : void
      {
         setSize(415,300);
         this._questManager = QuestDataManager.getInstance();
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_RankWindow_RankListBg",true);
         if(_loc1_.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
      }
   }
}

