"""智能英语学习系统 — 数据库模型"""

from sqlalchemy import create_engine, Column, String, Integer, Float, Boolean, DateTime, Text, ForeignKey, JSON
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

Base = declarative_base()


def gen_id():
    return str(uuid.uuid4())


class User(Base):
    """用户"""
    __tablename__ = "users"
    id = Column(String(36), primary_key=True, default=gen_id)
    phone = Column(String(20), unique=True, index=True)
    nickname = Column(String(100))
    avatar_url = Column(String(500), default="")
    grade_id = Column(String(36))
    school_name = Column(String(200), default="")
    total_study_days = Column(Integer, default=0)
    total_duration_minutes = Column(Integer, default=0)
    created_at = Column(DateTime, default=datetime.utcnow)

    study_records = relationship("StudyRecord", back_populates="user")
    pronunciation_records = relationship("PronunciationRecord", back_populates="user")


class Textbook(Base):
    """课本"""
    __tablename__ = "textbooks"
    id = Column(String(36), primary_key=True, default=gen_id)
    name = Column(String(200))
    version = Column(String(50))  # pep / 外研版 / 译林版
    grade_id = Column(String(36))
    units = relationship("Unit", back_populates="textbook", cascade="all, delete-orphan")


class Unit(Base):
    """单元"""
    __tablename__ = "units"
    id = Column(String(36), primary_key=True, default=gen_id)
    textbook_id = Column(String(36), ForeignKey("textbooks.id"))
    name = Column(String(200))
    order = Column(Integer)
    textbook = relationship("Textbook", back_populates="units")
    lessons = relationship("Lesson", back_populates="unit", cascade="all, delete-orphan")


class Lesson(Base):
    """课文"""
    __tablename__ = "lessons"
    id = Column(String(36), primary_key=True, default=gen_id)
    unit_id = Column(String(36), ForeignKey("units.id"))
    title = Column(String(200))
    page_number = Column(Integer)
    audio_url = Column(String(500))
    unit = relationship("Unit", back_populates="lessons")
    sentences = relationship("Sentence", back_populates="lesson", cascade="all, delete-orphan")
    words = relationship("Word", back_populates="lesson", cascade="all, delete-orphan")


class Sentence(Base):
    """句子"""
    __tablename__ = "sentences"
    id = Column(String(36), primary_key=True, default=gen_id)
    lesson_id = Column(String(36), ForeignKey("lessons.id"))
    english = Column(Text)
    chinese = Column(Text)
    order = Column(Integer)
    start_time = Column(Float, default=0)
    end_time = Column(Float, default=0)
    lesson = relationship("Lesson", back_populates="sentences")


class Word(Base):
    """单词"""
    __tablename__ = "words"
    id = Column(String(36), primary_key=True, default=gen_id)
    lesson_id = Column(String(36), ForeignKey("lessons.id"))
    word = Column(String(100))
    phonetic_uk = Column(String(100), default="")
    phonetic_us = Column(String(100), default="")
    meaning = Column(String(500))
    part_of_speech = Column(String(50))
    example_en = Column(Text, default="")
    example_zh = Column(Text, default="")
    audio_url = Column(String(500), default="")
    lesson = relationship("Lesson", back_populates="words")


class PronunciationRecord(Base):
    """跟读评测记录"""
    __tablename__ = "pronunciation_records"
    id = Column(String(36), primary_key=True, default=gen_id)
    user_id = Column(String(36), ForeignKey("users.id"))
    sentence_id = Column(String(36), ForeignKey("sentences.id"))
    audio_url = Column(String(500))
    overall_score = Column(Integer)
    accuracy = Column(Integer)
    fluency = Column(Integer)
    completeness = Column(Integer)
    intonation = Column(Integer)
    word_results = Column(JSON)  # 逐词结果
    created_at = Column(DateTime, default=datetime.utcnow)
    user = relationship("User", back_populates="pronunciation_records")


class StudyRecord(Base):
    """学习记录"""
    __tablename__ = "study_records"
    id = Column(String(36), primary_key=True, default=gen_id)
    user_id = Column(String(36), ForeignKey("users.id"))
    module = Column(String(50))  # textbook / pronunciation / vocabulary / listening
    duration_minutes = Column(Integer, default=0)
    target_id = Column(String(36), default="")
    created_at = Column(DateTime, default=datetime.utcnow)
    user = relationship("User", back_populates="study_records")


class CheckIn(Base):
    """每日打卡"""
    __tablename__ = "checkins"
    id = Column(String(36), primary_key=True, default=gen_id)
    user_id = Column(String(36), ForeignKey("users.id"))
    checkin_date = Column(DateTime, default=datetime.utcnow)
    continuous_days = Column(Integer, default=0)


class WordBook(Base):
    """生词本"""
    __tablename__ = "wordbook"
    id = Column(String(36), primary_key=True, default=gen_id)
    user_id = Column(String(36), ForeignKey("users.id"))
    word_id = Column(String(36), ForeignKey("words.id"))
    error_count = Column(Integer, default=0)
    last_review = Column(DateTime)
    next_review = Column(DateTime)
    created_at = Column(DateTime, default=datetime.utcnow)
